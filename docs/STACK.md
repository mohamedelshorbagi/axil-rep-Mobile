# Stack — axil-rep-Mobile

Status date: 2026-12-03. Versions below were pinned by the scaffold task AXILR-160 from `flutter --version` and `flutter pub add` (pub.dev) on 2026-12-03.

## Technology table
| Item | Choice | Version / status |
|---|---|---|
| Framework | Flutter (stable channel) | Flutter 3.50.1, Dart 3.14.0 (pubspec requires flutter >=3.50.1, sdk ^3.14.0) |
| Android build JDK | JDK 21 (verified with Microsoft OpenJDK 21.0.13) | Required: Android lint in release builds crashes on JDK 17 (`List.removeLast`, found in AXILR-154). Point Flutter at it with `flutter config --jdk-dir <jdk-21 path>`; Android Studio's bundled JDK 17 is not enough |
| State management | flutter_bloc | 9.1.2 (D6) |
| Local storage / offline queue | Drift (SQLite) | drift 2.35.4, drift_flutter 0.3.1; dev: drift_dev 2.35.3, build_runner 2.17.1 (D6) |
| Push | firebase_messaging (FCM) | firebase_messaging 17.1.0, firebase_core 5.2.0 (D6); one Firebase project per company, configured by the flavor task |
| Maps / GPS | google_maps_flutter plus a location package | google_maps_flutter 2.20.0 (D5); geolocator 14.1.2 (approved by the owner 2026-12-04 for AXILR-82: GPS check-in and mock-location flag) |
| HTTP client | http | 1.6.0 (approved by the owner 2026-12-03 for AXILR-44) |
| Audio recording | record | 7.2.0 (approved by the owner 2026-12-04 for AXILR-82: visit voice notes; transcription is V2) |
| Camera photo | image_picker | 1.2.4 (approved by the owner 2026-12-04 for AXILR-107: proof-of-delivery photo; opens the phone's own camera) |
| Secure storage | flutter_secure_storage | 11.2.0 (defaults accepted 2026-12-03) |
| Tests | flutter_test and integration_test | Flutter SDK packages; lints: flutter_lints 6.0.0 |
| UI library and i18n | material_ui (the Material library Flutter 3.50 templates use), flutter_localizations, intl | material_ui 1.12.0, intl 0.20.3; flutter gen-l10n from `assets/i18n/*.arb` |
| CI | GitHub Actions: analyze and test on every PR | deferred by the owner; GitHub CI comes later |

Each company ships its own store build with its own Firebase and Maps configuration.

## Decisions approved by the project owner (2026-12-02)
| # | Decision | Applies to |
|---|---|---|
| D1 | The SQL in axil-rep-DB is the single source of truth for the schema; migrations are plain SQL run by Flyway. The BE uses EF Core only to map and query tables and has NO EF migrations. | DB, BE |
| D2 | Each company deploys into its own cloud or on-premises. We ship container images and a deployment guide; nothing is tied to one cloud vendor. | all |
| D3 | Auth is ASP.NET Core Identity with JWT access tokens and rotating refresh tokens. Roles and scopes travel as claims. Pharmacies sign in by phone number; the first password is set through an SMS link. | BE, FE, Mobile, Mobile-ph |
| D4 | SMS goes through an ISmsSender interface; provider and credentials are per-company configuration. One real adapter plus a log-only development stub. The first provider is NOT chosen yet. | BE |
| D5 | Maps use Google Maps with an API key supplied per company in configuration. | FE, Mobile, Mobile-ph |
| D6 | Flutter apps use Bloc for state, Drift (SQLite) for local storage and FCM for push. | Mobile, Mobile-ph |
| D7 | The Angular apps use PrimeNG. English and Arabic with RTL are required. | FE |

## Defaults accepted
On 2026-12-03 the project owner accepted every item Claude had proposed. GitHub CI is deferred: no workflow files are added until the owner asks. Still open: the first SMS provider, the background job library (BE) and the location package.

## Version policy
- "Verified" means checked against the package registry or the vendor's support page on 2026-12-02.
- NuGet and pub.dev could not be reached from the session that wrote this file, so those package versions are NOT recorded here. The scaffold task must read the exact versions from the package manager, record them in this file, and have them confirmed in its PR.
- Never copy a version from memory.

## Verification commands
Run from the repository root. Never claim a check passed unless it was run.

```bash
flutter pub get
flutter analyze
flutter test
flutter test integration_test   # needs a device or emulator
flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json
```

Packages are pinned to exact versions in `pubspec.yaml`; `pubspec.lock` is committed.

## Web preview (development only, AXILR-161)
The app also builds for the web so it can be clicked through in a browser while developing, always with the mock backend (`flavors/demo/dart_defines.json`). It is not a delivery target: stores get the Android and iOS builds only, and no web hosting is planned. The offline store needs two files in `web/`, taken from the official releases and tied to the pinned versions:

| File | Source | Must match |
|---|---|---|
| `web/sqlite3.wasm` | https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.2 | sqlite3 3.9.2 (transitive) |
| `web/drift_worker.js` | https://github.com/simolus3/drift/releases/tag/drift-2.35.4 | drift 2.35.4 |

Replace both whenever drift or sqlite3 changes version in `pubspec.lock`.
Companion packages added by AXILR-160 and awaiting the owner's confirmation in its PR: drift_flutter, drift_dev, build_runner, firebase_core, intl, material_ui.
