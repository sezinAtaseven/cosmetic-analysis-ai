# Cosmetic Analysis 3.0

Cosmetic Analysis helps people read cosmetic labels. Paste an ingredient list or open a photo, check the text, and explore the evidence for each ingredient. The interface is in Turkish. The current analysis flow works without an account.

[Quick start](#quick-start-on-windows) · [Architecture](#architecture) · [Matching and evidence](#matching-and-evidence) · [Test results](#verified-results) · [Project history](#project-history)

![V3 home screen in Chrome with text and photo entry options](docs/screenshots/v3-home.png)

## Reading a result

<img align="right" width="240" src="docs/screenshots/v3-mobile.png" alt="V3 results in a 390 by 844 Chrome viewport with four category filters">

The screenshots come from the running Flutter Web app in Chrome. The narrow view shows a test list of five names. Four matched the catalog. Three had enough evidence for a color other than grey. This is why the two counts differ.

| Color | Meaning in this app |
| --- | --- |
| Red | High concern. The current rules cover a documented ban or a selected H350 or H350i classification. |
| Yellow | A reviewed concern needs attention. Check the conditions and the source. |
| Green | A positive assessment applies to specific uses and concentrations. |
| Grey | The name needs confirmation or the evidence is insufficient. |

Select a color to filter the list. Open an ingredient to see its tags, source, conditions and catalog date. A name can have several tags. The chart counts label names, so two names for the same substance can appear separately.

**The colors describe ingredient evidence.** The app cannot determine the safety of a finished product from a list of names. Concentration, exposure and use matter. A catalog match alone never gives a green result.

<br clear="right">

## Project history

| Period | Milestone |
| --- | --- |
| May 23–24, 2026 | The first version combined a Flutter client, a Python FastAPI service, SQLite and JSON catalogs. It included accounts, profiles and analysis. The first project README followed. |
| December 6, 2026 | The project prepared a clean V2 baseline, removed local data from version control and moved the legacy JWT key to the environment. The team documented the history cleanup and GitHub synchronization. |
| December 6–7, 2026 | V2 introduced Java 17, Spring Boot, PostgreSQL, Flyway and the analysis API. Flutter gained a label editor, manual entry, mobile OCR and a Windows launcher. |
| December 7, 2026 | V2 added the EU glossary, browser OCR, reviewed tags, multilingual aliases and rule-based scores. Later imports covered historical functions, fragrance labels and CLP hazards. |
| December 27, 2026 | V3 added label section detection, image controls, spelling suggestions and evidence categories. The new interface shows coverage, filters and sources. The API still returns the V2 score for older clients. |

The [change log](CHANGELOG.md) records individual changes. The [roadmap](ROADMAP.md) and [scope notes](docs/PRODUCT_SCOPE.md) explain how the project evolved. Some older guides describe V2 scoring.

## Architecture

```mermaid
flowchart TD
    A[Manual entry] --> D[Flutter label editor]
    B[Web photo] --> C[Tesseract.js in the browser]
    C --> D
    M[Android or iOS photo] --> N[ML Kit on the device]
    N --> D
    D -->|Reviewed text over HTTP| E[Spring Boot analysis API]
    E --> F[Parser and INCI matcher]
    F --> G[Evidence rules]
    H[(PostgreSQL)] --> F
    H --> G
    I[Flyway migrations and catalog imports] --> H
    G --> J[Flutter results and source links]
    J -->|Confirm a spelling suggestion| D
```

| Location | Responsibility |
| --- | --- |
| [kozmetik_ui](kozmetik_ui/) | Flutter and Dart client. The active screens remain in [lib/v2](kozmetik_ui/lib/v2/). The web photo pipeline is in [label_ocr.js](kozmetik_ui/web/label_ocr.js). |
| [backend-java](backend-java/) | Java 17, Spring Boot 4.2.0, Maven Wrapper, Spring Data JPA and JDBC. The API reads catalog and evidence records from PostgreSQL. |
| [Migrations](backend-java/src/main/resources/db/migration/) | Flyway V1–V10 manage the schema, evidence, source releases and review metadata. |
| [backend/data](backend/data/) and [tools](tools/) | Legacy catalog input and scripts for preparing EU source data. |
| [backend](backend/) | Historical Python API. V3 runs independently of this service. |
| [tests/browser](tests/browser/) | Playwright tests in Chrome against a running Flutter app and Java API. |

The photo stays in the browser or on the mobile device. The web app downloads OCR engine files and language data. When you submit the editor, the app sends text to the configured API. The analysis endpoint does not save the submitted label or sensitivity names.

## Matching and evidence

1. **Prepare the photo.** Web OCR accepts files up to 20 MB. Optional controls rotate the image in quarter turns or crop 12% from each edge. The browser scales the image, adds a margin and converts it to grey. It uses global contrast for even light and a local brightness average for shadows or low contrast. Tesseract.js uses English recognition and automatic tilt correction. Mobile uses the Latin text recognizer in ML Kit.
2. **Find the list.** The editor looks for headings such as *Ingredients* and *İçindekiler*. It stops at common directions, warnings or address markers. You can restore the raw OCR text. The server also checks section boundaries and preserves brackets, numeric names and known names with commas.
3. **Match names.** The server normalizes Unicode, spacing and punctuation. It checks exact INCI names and aliases first. For names of at least five characters, it compares edits, including swaps of adjacent letters. It allows one edit, or two for names of at least 12 characters. It returns up to three candidates with at least 80% similarity. Numeric identifiers have an extra digit check.
4. **Confirm uncertain matches.** OCR confidence estimates the quality of the original reading. Spelling similarity measures how close a name is to a catalog entry. Neither confirms a suggestion. Selecting a candidate returns you to the editor for another review.
5. **Read reviewed evidence.** The API combines source records and selects the highest concern in the order red, yellow, green, grey. It stores the evidence type, level, conditions, citation, source release and local record date. A catalog update date may differ from the publication date.

V2 assigned weights to eligible tags, limited ingredient scores to 0–5 and averaged the scored ingredients by identity. Missing scores were excluded. V3 keeps those fields for compatibility. Its main results screen shows evidence coverage instead of a product score.

### Catalog and sources

The verified local catalog held **30,423 ingredient records**. The EU glossary contributed **30,418 source entries**. The sets overlap. Only a subset has reviewed safety evidence.

- [EU glossary 2025/1175](https://eur-lex.europa.eu/eli/dec_impl/2025/1175/oj/eng) and [CosIng](https://single-market-economy.ec.europa.eu/sectors/cosmetics/cosmetic-ingredient-database_en) explain ingredient names. A listing alone does not establish approval.
- [Decision 2006/257/EC](https://eur-lex.europa.eu/eli/dec/2006/257/oj/eng) provides historical functions and identifiers. The [database guide](docs/DATABASE.md) covers imports, matching and reuse terms.
- [EU fragrance rules](https://eur-lex.europa.eu/eli/reg/2023/1545/oj/eng), [CLP Annex VI](https://eur-lex.europa.eu/eli/reg/2008/1272/2025-09-01/eng) and [ECHA guidance](https://echa.europa.eu/documents/10162/2324906/clp_labelling_en.pdf/89628d94-573a-4024-86cc-0b4052a74d65) support selected labels and hazard codes. The CLP snapshot dates from September 1, 2025.
- Examples include the [SCCS opinion on genistein and daidzein](https://health.ec.europa.eu/publications/genistein-and-daidzein_en), the [glycerin safety review](https://pubmed.ncbi.nlm.nih.gov/31840548/) and [EU Regulation 2021/1902](https://eur-lex.europa.eu/eli/reg/2021/1902/oj/eng).

## Quick start on Windows

Install Git, JDK 17, PostgreSQL 17 with command-line tools, Flutter 3.38.9 with Dart 3.10.8 and Python 3.12. The launcher uses Python to serve the Flutter Web build. The first build needs network access for dependencies.

```powershell
git clone https://github.com/sezinAtaseven/cosmetic-analysis-ai.git
cd cosmetic-analysis-ai
flutter doctor
```

For a new installation, open `psql` as a PostgreSQL administrator. Create the local role and database once. The password prompt keeps the password out of the command text.

```sql
CREATE ROLE cosmetic_dev LOGIN;
\password cosmetic_dev
CREATE DATABASE cosmetic_analysis OWNER cosmetic_dev;
```

If you already have a database, back it up before applying migrations. To keep V2 unchanged, use a separate database and the manual steps below. The launcher targets `cosmetic_analysis` and can reuse running services and old builds.

From the repository root, run the following command in PowerShell.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\start-dev.ps1
```

The launcher checks PostgreSQL on port 5432, imports missing catalog data, starts the API and serves Flutter Web. It checks health, the browser origin and an Aqua analysis. Open [the local app](http://localhost:7357). The API listens on port 8080.

On the first run, enter the database password at the hidden prompt. Windows saves an encrypted credential in the ignored file `.env.dev.credential`. Use `-UpdateCredential` after a password change or `-NoBrowser` to skip opening the browser. For other PostgreSQL installations, set `-PostgresService` and `-PostgresBin`.

## Manual setup and branch changes

Stop older services that use the same ports. Rebuild both apps when switching versions. The examples below use a separate development database called `cosmetic_v3`. Create it first with the same owner as above. See [.env.example](.env.example) for configuration names.

### Java and PostgreSQL

In a new PowerShell terminal at the repository root, run these commands. Use a dedicated local role. The password stays in the process environment.

```powershell
$login = Get-Credential -UserName cosmetic_dev -Message 'Local PostgreSQL'
$env:DB_USERNAME = $login.UserName
$env:DB_PASSWORD = $login.GetNetworkCredential().Password
$env:DB_URL = 'jdbc:postgresql://127.0.0.1:5432/cosmetic_v3'
$env:ANALYSIS_WEB_ORIGIN = 'http://localhost:7357'
cd backend-java
.\mvnw.cmd -DskipTests package
$jar = 'target/backend-java-0.1.0-SNAPSHOT.jar'
java -jar $jar --spring.main.web-application-type=none --catalog.import.enabled=true --catalog.import.directory=../backend/data
java -jar $jar --spring.main.web-application-type=none --catalog.glossary.enabled=true
java -jar $jar
```

The first launch applies Flyway migrations. The legacy import keeps existing records and marks legacy data as unverified. The glossary import can run again without duplicating entries. On Linux and macOS use `./mvnw` and set the same environment variables in your shell. The default bind address is `127.0.0.1`. Use `SERVER_ADDRESS` and `SERVER_PORT` to change it.

### Flutter Web

In a second terminal at the repository root, run the following commands.

```powershell
cd kozmetik_ui
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 7357 --dart-define=ANALYSIS_API_URL=http://localhost:8080
```

Keep the browser origin identical to `ANALYSIS_WEB_ORIGIN`. To refresh the files used by the Windows launcher, run `flutter build web --release --dart-define=ANALYSIS_API_URL=http://localhost:8080` from the same directory.

### API checks

```powershell
Invoke-RestMethod http://127.0.0.1:8080/api/health
Invoke-RestMethod -Method Post -Uri http://127.0.0.1:8080/api/v1/analysis -ContentType 'application/json' -Body '{"text":"Aqua, Glycer1n, Genistein"}'
```

Health should return `{"status":"UP"}`. The second request checks catalog access. Look for `EXACT` on Aqua and a suggestion for Glycer1n. The API accepts up to 10,000 characters and 100 parsed fragments. The optional `sensitivities` field accepts up to 20 names. See the [analysis guide](docs/ANALYSIS_ENGINE.md) for the base contract.

## Verified results

Local checks on December 27, 2026 used Windows, PostgreSQL 17 and real Chrome. The Java tests used an isolated database. The browser suite used a separate populated instance.

| Check | Result | Scope |
| --- | --- | --- |
| Maven clean verify | 27 passed, 0 skipped | JUnit, Cucumber, matching, migrations, repositories and API integration |
| Flutter analysis | No issues | Active client code in `lib/v2` and tests |
| Flutter tests | 11 passed | API parsing, editing, confirmation, error states and accessibility |
| Chrome with Playwright | 4 passed | Manual analysis, editable photo OCR, narrow layout, filtering, source controls and synthetic OCR |
| Flutter Web release build | Passed with a font warning | The build reported a missing CupertinoIcons font. The tested screens rendered in Chrome. |

### Repeat the checks

Use a separate empty database and role for Maven. In a fresh terminal, set `DB_URL`, `DB_USERNAME` and `DB_PASSWORD` for that test database only. Never point these tests at a database with user data. Run each block from the repository root.

```powershell
cd backend-java
.\mvnw.cmd clean verify
```

```powershell
cd kozmetik_ui
flutter pub get
flutter analyze lib/v2 test
flutter test
```

For the browser suite, install Node.js, npm and Chrome. Start a separate API with the catalog loaded and a web build that points to it. Set the test URL to that running app. The example uses the preview port from the verified run.

```powershell
cd tests/browser
npm ci
$env:ANALYSIS_TEST_WEB_URL = 'http://localhost:7358'
npm test
```

### Synthetic OCR benchmark

The [browser test](tests/browser/analysis.spec.js) draws the same six names under six conditions. It checks whole tokens after normalizing case and whitespace. A suggested correction does not count as an exact reading.

| Chrome canvas condition | Exact names |
| --- | ---: |
| Clear | 5/6 |
| Blur, 2.4 px | 6/6 |
| Uneven light | 5/6 |
| Tilt, −6° | 5/6 |
| Low contrast | 5/6 |
| Quarter turn with center crop | 5/6 |
| **Total** | **31/36 (86.1%)** |

The first global contrast run found 21 of 36 names (58.3%). The final run missed the same name five times. It read the capital I in `CI 77491` as a lowercase L. The API suggested the correct name and required confirmation.

**These are synthetic images.** The same cases helped tune the algorithm. This small regression check cannot estimate accuracy on real packaging. A high OCR confidence value can still accompany incorrect text.

## Limits and future checks

- Real product photos, curved containers, glare and worn labels still need testing. The mobile screenshot is a Chrome viewport. Physical Android and iOS devices were outside this test run.
- Missing headings and unmarked advertising can confuse the parser. Review the text before submitting it.
- Evidence coverage is incomplete. Source snapshots can become outdated. Future reviews should check new regulations and more ingredients.
- The legacy FastAPI service was outside the V3 test run. Its scan history has a [known compatibility issue](docs/TECHNICAL_AUDIT.md).

## Repository hygiene

Keep local databases, credentials, exports, logs and test reports out of Git. The legacy API requires an environment-provided `JWT_SECRET_KEY`. The Java analysis flow does not need that key. See [development rules](AGENTS.md), [architecture notes](docs/ARCHITECTURE.md) and the [UI guide](docs/UI_UX.md).
