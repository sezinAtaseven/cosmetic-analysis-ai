# Cosmetic Analysis

Cosmetic Analysis reads cosmetic product labels and checks ingredients against a catalog. Android and iOS use Google ML Kit to read labels. The web app can read a photo with Tesseract.js. You can also type or paste text. Results depend on the scan and the catalog.

## Project status

| Area | Available today | Planned for V2 |
|---|---|---|
| Backend | A Java 17 Spring Boot API with rule-based ingredient scoring | Improve the set of reviewed evidence |
| Data | PostgreSQL and Flyway for Java, with the old catalog and 30,418 published EU glossary entries | Add reviewed ingredient aliases, descriptions, and evidence |
| Client | Flutter Mobile and Flutter Web open photos and let you edit the scanned text | Measure accuracy on more real photos |
| Analysis | Reviews label names, shows source-based tags, and gives a score from 0 to 5 when there is enough evidence | Review more ingredients and measure results on more labels |

## V2 goal

Take a photo of an ingredient list, read the text with OCR, and look up each ingredient in our own catalog. The app shows benefits, neutral functions, and concerns when it has reviewed evidence. The score is an average for unique ingredients with enough evidence. It is the app's own ingredient rating. It cannot tell you whether a product is safe.

We use free tools and a rule-based scoring system. The EU catalog gives sources for many ingredient functions. When only part of a label can be scored, the app shows a partial score and the number of ingredients it could score. See the [product scope](docs/PRODUCT_SCOPE.md) and [catalog source notes](docs/DATABASE.md#toplu-kanıt-kaynakları).

EU fragrance allergen records include the label rules for products that stay on the skin and products that are rinsed off.

The app can display a substance hazard from the EU CLP list. A hazard label describes the substance. It does not give a risk rating for a finished product or change its score.

## Start V2 on Windows

Install Java 17, PostgreSQL 17 (with its command-line tools), Flutter with Dart 3.10.8, and Python 3.12. Create the local `cosmetic_analysis` database and its `cosmetic_dev` login as described in the [database guide](docs/DATABASE.md).

Open PowerShell in the repository root and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\start-dev.ps1
```

This command sets the execution policy for the new PowerShell process only. On the first run, enter the PostgreSQL password at the hidden prompt. After a successful database login, the script saves an encrypted Windows credential in the ignored `.env.dev.credential` file. Only the same Windows account on the same computer can use it. Run with `-UpdateCredential` after changing the database password. You can also set `DB_USERNAME` and `DB_PASSWORD` in the current PowerShell session to use them without saving them.

The script starts PostgreSQL if needed and loads the old catalog and EU glossary when they are missing. It starts the API and serves Flutter Web from the local build. It checks the API health, browser origin, and a sample analysis before opening `http://localhost:7357`. A compatible service that is already running can continue to run. An unrelated service on either port must be resolved before the app can use that port.

The API uses port `8080` and PostgreSQL uses port `5432`. Keep the web address as `http://localhost:7357` so it matches the allowed origin. For a different PostgreSQL installation, pass `-PostgresService` and `-PostgresBin`. Pass `-NoBrowser` to run the startup checks without opening a browser. Launcher logs are under `backend-java/target`.

The launcher reuses existing build files. After changing the Java or Flutter source, use the build commands below to refresh those files before starting the updated services. Use a separate database for the Java tests.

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

After the old catalog, load the bundled EU list of label names. The import can run again without adding duplicate records. The list helps the app match names. See the [catalog source and reuse notes](docs/DATABASE.md#resmî-ab-sözlüğü).

```powershell
java -jar target/backend-java-0.1.0-SNAPSHOT.jar --spring.main.web-application-type=none --catalog.glossary.enabled=true
```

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

Choose **İçerik gir** for manual entry or **Tarama seçenekleri** to open a photo. Web OCR downloads free engine files and runs in the browser. The photo stays in the browser. Check the text before sending it for analysis. Use a sharp, well-lit photo cropped to the ingredient list. The app uses the catalog in the database connected to Java. Test imports only affect the test database.

Use a separate test database for the browser suite. With a test web app and API running, set `ANALYSIS_TEST_WEB_URL` to the test app address. Run `npm ci` and `npm test` in `tests/browser` to check manual entry and photo scanning in Chrome. Maven also runs the Cucumber scoring scenarios.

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
