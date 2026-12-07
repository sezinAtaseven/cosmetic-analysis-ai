#Requires -Version 5.1
[CmdletBinding()]
param(
    [string]$PostgresService = 'postgresql-x64-17',
    [string]$PostgresBin = "$env:ProgramFiles\PostgreSQL\17\bin",
    [string]$DatabaseUser = 'cosmetic_dev',
    [switch]$UpdateCredential,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$backendDir = Join-Path $PSScriptRoot 'backend-java'
$webDir = Join-Path $PSScriptRoot 'kozmetik_ui'
$webBuild = Join-Path $webDir 'build/web'
$jar = 'target/backend-java-0.1.0-SNAPSHOT.jar'
$credentialPath = Join-Path $PSScriptRoot '.env.dev.credential'
$database = 'cosmetic_analysis'
$api = 'http://localhost:8080'
$web = 'http://localhost:7357'
$apiProbe = 'http://127.0.0.1:8080'
$webProbe = 'http://127.0.0.1:7357'
$psql = Join-Path $PostgresBin 'psql.exe'

function Test-LocalPort([int]$Port) {
    $client = [Net.Sockets.TcpClient]::new()
    try {
        $client.Connect('127.0.0.1', $Port)
        return $true
    } catch [Net.Sockets.SocketException] {
        return $false
    } finally {
        $client.Dispose()
    }
}

function Wait-Http([string]$Url, [Diagnostics.Process]$Process, [string]$LogFile) {
    $deadline = [DateTime]::UtcNow.AddSeconds(90)
    do {
        if ($Process.HasExited) { break }
        try {
            return Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 2
        } catch {
            Start-Sleep -Milliseconds 500
        }
    } while ([DateTime]::UtcNow -lt $deadline)
    throw "No HTTP response from $Url. See $LogFile."
}

function Invoke-DatabaseQuery([string]$Sql) {
    $env:PGPASSWORD = $env:DB_PASSWORD
    try {
        $result = & $psql -X -w -h 127.0.0.1 -p 5432 -d $database -U $env:DB_USERNAME -At -v ON_ERROR_STOP=1 -c $Sql
    } finally {
        [Environment]::SetEnvironmentVariable('PGPASSWORD', $originalEnvironment['PGPASSWORD'], 'Process')
    }
    if ($LASTEXITCODE -ne 0) {
        throw 'PostgreSQL query failed. Check the role and password, or run with -UpdateCredential.'
    }
    return $result
}

function Get-CatalogCounts {
    $tablesExist = Invoke-DatabaseQuery @'
select to_regclass('public.ingredients') is not null
   and to_regclass('public.products') is not null
   and to_regclass('public.product_ingredients') is not null;
'@
    if ($tablesExist -ne 't') { return 0, 0, 0 }
    $counts = Invoke-DatabaseQuery @'
select (select count(*) from public.ingredients),
       (select count(*) from public.products),
       (select count(*) from public.product_ingredients);
'@
    return ($counts -split '\|') | ForEach-Object { [long]$_ }
}

function Test-CatalogCounts([long[]]$Counts) {
    # Minimum counts from the bundled catalog and its import integration test.
    return ($Counts[0] -ge 106 -and $Counts[1] -ge 19 -and $Counts[2] -ge 154)
}

function Get-GlossaryCount {
    $hasTable = Invoke-DatabaseQuery "select to_regclass('public.ingredient_source_entries') is not null;"
    if ($hasTable -ne 't') { return 0 }
    return [long](Invoke-DatabaseQuery "select count(*) from public.ingredient_source_entries where source_code = 'EU-2025-1175';")
}

$environmentNames = 'PGPASSWORD', 'DB_URL', 'DB_USERNAME', 'DB_PASSWORD', 'SERVER_ADDRESS', 'SERVER_PORT', 'ANALYSIS_WEB_ORIGIN'
$originalEnvironment = @{}
foreach ($name in $environmentNames) {
    $originalEnvironment[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
}
$mutex = [Threading.Mutex]::new($false, 'Local\CosmeticAnalysisV2StartDev')
$lockAcquired = $false
try {
    try { $lockAcquired = $mutex.WaitOne(0) } catch [Threading.AbandonedMutexException] { $lockAcquired = $true }
    if (!$lockAcquired) { throw 'Another Cosmetic Analysis launcher is already running.' }
    if (!(Test-Path -LiteralPath $psql -PathType Leaf)) { throw 'psql.exe was not found. Set -PostgresBin to the PostgreSQL bin directory.' }

    $service = Get-Service -Name $PostgresService
    if ($service.Status -ne 'Running') {
        Start-Service -Name $PostgresService -ErrorAction Stop
        $service.WaitForStatus('Running', [TimeSpan]::FromSeconds(30))
    }
    & (Join-Path $PostgresBin 'pg_isready.exe') -h 127.0.0.1 -p 5432 -t 5
    if ($LASTEXITCODE -ne 0) { throw 'PostgreSQL is not accepting connections on port 5432.' }

    $saveCredential = $false
    if ($UpdateCredential -or (!$env:DB_PASSWORD -and !(Test-Path -LiteralPath $credentialPath))) {
        $password = Read-Host "PostgreSQL password for $DatabaseUser" -AsSecureString
        if (!$password.Length) { throw 'Enter the password for the local PostgreSQL role.' }
        $credential = [PSCredential]::new($DatabaseUser, $password)
        $saveCredential = $true
    } elseif ($env:DB_PASSWORD) {
        $role = if ($env:DB_USERNAME) { $env:DB_USERNAME } else { $DatabaseUser }
        $password = ConvertTo-SecureString $env:DB_PASSWORD -AsPlainText -Force
        $credential = [PSCredential]::new($role, $password)
    } else {
        $credential = Import-Clixml -LiteralPath $credentialPath
    }
    $env:DB_URL = "jdbc:postgresql://127.0.0.1:5432/$database"
    $env:DB_USERNAME = $credential.UserName
    $env:DB_PASSWORD = $credential.GetNetworkCredential().Password
    $env:SERVER_ADDRESS = '127.0.0.1'
    $env:SERVER_PORT = '8080'
    $env:ANALYSIS_WEB_ORIGIN = $web

    $null = Invoke-DatabaseQuery 'select 1;'
    if ($saveCredential) { $credential | Export-Clixml -LiteralPath $credentialPath }

    $counts = Get-CatalogCounts
    $catalogReady = Test-CatalogCounts $counts
    $glossaryCount = Get-GlossaryCount
    if (!$catalogReady -or $glossaryCount -ne 30418 -or !(Test-LocalPort 8080)) {
        $java = (Get-Command java.exe -CommandType Application | Select-Object -First 1).Source
        Push-Location $backendDir
        try {
            $jarReady = $false
            if (Test-Path -LiteralPath $jar) {
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $archive = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $jar).Path)
                try {
                    $migrationDir = Join-Path $backendDir 'src/main/resources/db/migration'
                    $requiredEntries = @('BOOT-INF/classes/catalog/eu-2025-1175.tsv') + @(
                        Get-ChildItem -LiteralPath $migrationDir -Filter 'V*__*.sql' -File |
                            ForEach-Object { "BOOT-INF/classes/db/migration/$($_.Name)" }
                    )
                    $missingEntries = $requiredEntries | Where-Object { $null -eq $archive.GetEntry($_) }
                    $jarReady = !$missingEntries
                } finally {
                    $archive.Dispose()
                }
            }
            if (!$jarReady) {
                & .\mvnw.cmd -DskipTests package
                if ($LASTEXITCODE -ne 0) { throw 'The backend build failed.' }
            }
            if (!$catalogReady) {
                $importLog = Join-Path $backendDir 'target/dev-catalog.log'
                & $java -jar $jar --spring.main.web-application-type=none --catalog.import.enabled=true --catalog.import.directory=../backend/data *> $importLog
                if ($LASTEXITCODE -ne 0) { throw "The catalog import failed. See $importLog." }
                $counts = Get-CatalogCounts
                if (!(Test-CatalogCounts $counts)) {
                    throw "The catalog is still incomplete. See $importLog."
                }
            }
            if ($glossaryCount -ne 30418) {
                $glossaryLog = Join-Path $backendDir 'target/dev-glossary.log'
                & $java -jar $jar --spring.main.web-application-type=none --catalog.glossary.enabled=true *> $glossaryLog
                if ($LASTEXITCODE -ne 0) { throw "The glossary import failed. See $glossaryLog." }
                $glossaryCount = Get-GlossaryCount
                if ($glossaryCount -ne 30418) { throw "The glossary is incomplete. See $glossaryLog." }
                $counts = Get-CatalogCounts
            }
        } finally {
            Pop-Location
        }
    }
    Write-Host ("Catalog: {0} ingredients, {1} products, {2} product ingredients." -f $counts)
    Write-Host "EU glossary: $glossaryCount source entries."

    if (Test-LocalPort 8080) {
        $health = Invoke-WebRequest -UseBasicParsing -Uri "$apiProbe/api/health" -TimeoutSec 5
    } else {
        $java = (Get-Command java.exe -CommandType Application | Select-Object -First 1).Source
        $backendLog = Join-Path $backendDir 'target/dev-backend.log'
        $backendProcess = Start-Process -FilePath $java -ArgumentList '-jar', $jar -WorkingDirectory $backendDir -WindowStyle Hidden -PassThru -RedirectStandardOutput $backendLog -RedirectStandardError (Join-Path $backendDir 'target/dev-backend-error.log')
        $health = Wait-Http "$apiProbe/api/health" $backendProcess $backendLog
    }
    if (($health.Content | ConvertFrom-Json).status -ne 'UP') { throw 'Port 8080 did not return the expected API health status.' }

    $analysisUri = "$apiProbe/api/v1/analysis"
    $preflight = Invoke-WebRequest -UseBasicParsing -Method Options -Uri $analysisUri -TimeoutSec 5 -Headers @{
        Origin = $web
        'Access-Control-Request-Method' = 'POST'
        'Access-Control-Request-Headers' = 'content-type'
    }
    if ($preflight.Headers['Access-Control-Allow-Origin'] -ne $web) { throw "The backend must allow the web origin $web." }
    $analysis = Invoke-WebRequest -UseBasicParsing -Method Post -Uri $analysisUri -TimeoutSec 10 -Headers @{ Origin = $web } -ContentType 'application/json' -Body '{"text":"Aqua"}'
    $analysisBody = $analysis.Content | ConvertFrom-Json
    if ($analysis.Headers['Access-Control-Allow-Origin'] -ne $web -or $analysisBody.items[0].method -ne 'EXACT') {
        throw 'The analysis API did not return a catalog match with the expected CORS header.'
    }
    if ($null -eq $analysisBody.productAssessment.score -or $analysisBody.productAssessment.score -ne 0) {
        throw 'The API did not return the expected Aqua score. Check that port 8080 serves the current backend build.'
    }
    Write-Host 'Backend health, CORS and Aqua analysis passed.'
    Remove-Item Env:DB_PASSWORD -ErrorAction SilentlyContinue
    Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue

    if (!(Test-LocalPort 7357)) {
        $python = (Get-Command python.exe -CommandType Application | Select-Object -First 1).Source
        $missingFiles = 'index.html', 'version.json', 'flutter_bootstrap.js', 'main.dart.js', 'label_ocr.js' |
            Where-Object { !(Test-Path -LiteralPath (Join-Path $webBuild $_) -PathType Leaf) }
        if ($missingFiles) {
            Push-Location $webDir
            try {
                & flutter build web --release "--dart-define=ANALYSIS_API_URL=$api"
                if ($LASTEXITCODE -ne 0) { throw 'The Flutter Web build failed.' }
            } finally {
                Pop-Location
            }
        }
        $webLog = Join-Path $backendDir 'target/dev-web.log'
        $webProcess = Start-Process -FilePath $python -ArgumentList '-m', 'http.server', '7357', '--bind', '127.0.0.1' -WorkingDirectory $webBuild -WindowStyle Hidden -PassThru -RedirectStandardOutput $webLog -RedirectStandardError (Join-Path $backendDir 'target/dev-web-error.log')
        $null = Wait-Http "$webProbe/version.json" $webProcess $webLog
    }
    $version = Invoke-RestMethod -Uri "$webProbe/version.json" -TimeoutSec 5
    if ($version.app_name -ne 'kozmetik_ui') { throw 'Port 7357 is in use by another website.' }
    Write-Host "Cosmetic Analysis is ready at $web"
    if (!$NoBrowser) { Start-Process $web }
} finally {
    foreach ($name in $environmentNames) {
        [Environment]::SetEnvironmentVariable($name, $originalEnvironment[$name], 'Process')
    }
    if ($lockAcquired) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
