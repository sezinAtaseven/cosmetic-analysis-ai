# Cosmetic Analysis

Cosmetic Analysis reads cosmetic product labels and checks ingredients against a catalog. The Android and iOS app uses Google ML Kit to read labels. The web app accepts typed or pasted text. Its results depend on the quality of the scan and the catalog.

## Project status

| Area | Available today | Planned for V2 |
|---|---|---|
| Backend | The existing Python API and a Java 17 Spring Boot API with ingredient analysis | Account features with Spring Security |
| Data | SQLite for Python. PostgreSQL and Flyway for Java, with an optional import of the old catalog | Add reviewed ingredient sources and resolve missing catalog names |
| Client | Flutter Mobile and Flutter Web use the Java API without an account | Improve the mobile flow after device testing |
| Analysis | The Java API returns exact matches, alias matches, and possible spelling matches | Expand the catalog with reviewed sources and test more label examples |

## Run the V2 Java backend

Install a Java 17 JDK and PostgreSQL. The Maven Wrapper downloads Maven and the project dependencies on the first run.

Create an empty PostgreSQL database and a login role that owns it. For tests, use a separate empty database and a dedicated role. See the [database guide](docs/DATABASE.md) for setup details.

Set these variables in the shell that starts the app or runs the tests.

| Variable | Value |
|---|---|
| `DB_URL` | JDBC URL for the selected database, such as `jdbc:postgresql://127.0.0.1:5432/cosmetic_analysis` |
| `DB_USERNAME` | PostgreSQL login role |
| `DB_PASSWORD` | Password for that role |
| `SERVER_ADDRESS` | Optional. Defaults to `127.0.0.1`. |
| `SERVER_PORT` | Optional. Defaults to `8080`. |
| `ANALYSIS_WEB_ORIGIN` | Exact web app origin, such as `http://localhost:7357`. Leave it empty when both apps use the same origin. |

The [environment example](.env.example) lists the variable names. Set the password through your shell or a secret manager. Spring Boot reads the process environment. It does not load the example file.

Run the build and tests from the repository root. Point `DB_URL` to your test database for this step.

```powershell
cd backend-java
.\mvnw.cmd clean verify
```

To start the app, point the database variables to your development database and run the following command in `backend-java`.

```powershell
.\mvnw.cmd spring-boot:run
```

On Linux and macOS, use `./mvnw` in both commands. Flyway applies the schema on startup. Open `http://127.0.0.1:8080/api/health` to check that the HTTP server is running. It returns HTTP 200 and `{"status":"UP"}`.

## Load the catalog and try ingredient analysis

Build the Java backend with `clean verify` using the test database. Then switch the database variables to your development database and run this command from `backend-java`.

```powershell
java -jar target/backend-java-0.1.0-SNAPSHOT.jar --spring.main.web-application-type=none --catalog.import.enabled=true --catalog.import.directory=../backend/data
```

The import keeps existing records and reports ingredient names it could not match. The old catalog is marked as unverified. The import leaves out the old scores and safety claims.

Start the Java API and send a JSON request to `POST /api/v1/analysis`.

```powershell
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/api/v1/analysis -ContentType 'application/json' -Body '{"text":"Aqua, Glycerln, Unknown XYZ"}'
```

The response shows matches, names that need review, and unmatched names. It also lists the source and its review status. A spelling suggestion needs your confirmation. The API gives no product safety score and does not store label text or sensitivity names. See the [analysis guide](docs/ANALYSIS_ENGINE.md) for the full request and response format.

## Open the Flutter app

Use a Flutter SDK with Dart 3.10.8, such as Flutter 3.38.9. Set `ANALYSIS_WEB_ORIGIN` before starting the Java API in PowerShell.

```powershell
$env:ANALYSIS_WEB_ORIGIN = 'http://localhost:7357'
.\mvnw.cmd spring-boot:run
```

From the repository root, open a second terminal and run the web app.

```powershell
cd kozmetik_ui
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 7357 --dart-define=ANALYSIS_API_URL=http://localhost:8080
```

Choose **İçerik gir** to open manual entry. Web photo scanning is still pending. The app uses the catalog in the database connected to Java. Run the catalog import on your development database to see matches. Test imports only affect the test database.

Use `flutter devices` to find a mobile target. Start it with `flutter run -d <device> --dart-define=ANALYSIS_API_URL=<api-url>`. Use an API address the device can reach. Android needs the Android SDK and JDK 17. iOS needs macOS and Xcode. To run the checks, use `flutter analyze`, `flutter test`, and `flutter build web --release`.

See the [UI and accessibility guide](docs/UI_UX.md) for the screen flows and current device test limits.

## Run the legacy Python API

Use Python 3.12 to run the legacy API.

From the repository root, start the Python API in PowerShell.

```powershell
cd backend
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
$env:JWT_SECRET_KEY = (& .\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_urlsafe(48))")
.\.venv\Scripts\python.exe -m uvicorn main:app
```

This command creates a fresh signing key for the current session. The API needs a key of at least 32 UTF-8 bytes. Store a key securely if tokens need to work across restarts. Open `http://127.0.0.1:8000/docs` for the API docs. The API uses SQLite in its working directory.

A Pydantic v2 issue can break scan history when it contains records. See the [technical review](docs/TECHNICAL_AUDIT.md) for details.

## Roadmap and deployment

The [roadmap](ROADMAP.md) lists the next steps. Planned options include Cloudflare Pages for Flutter Web, Render for Spring Boot, Neon for PostgreSQL, and GitHub Actions for builds and deployment.

See the [architecture](docs/ARCHITECTURE.md), [database guide](docs/DATABASE.md), [changelog](CHANGELOG.md), and [development rules](AGENTS.md) for more details.
