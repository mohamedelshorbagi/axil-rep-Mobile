# Testing — axil-rep-Mobile

## Required for this repository
unit tests for the sync queue, offline persistence and distance calculation; widget tests for each flow including Arabic/RTL; integration tests for check-in and offline-then-sync scenarios.

## Commands
Run from the repository root (set up by AXILR-160):

| Check | Command |
|---|---|
| Static analysis / lint | `flutter analyze` (rules in `analysis_options.yaml`, strict casts/inference/raw types) |
| Unit and widget tests | `flutter test` |
| Integration tests | `flutter test integration_test` (needs a connected device or emulator) |
| Build | `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` (Android; every Android build names a flavor, see FLAVORS.md); iOS builds need macOS |
| Run without a BE | `flutter run --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` (mock BE, see INTEGRATION.md) |
| Web preview (development only) | `flutter run -d web-server --web-port 8090 --dart-define-from-file=flavors/demo/dart_defines.json`, then open http://localhost:8090 (mock BE; see STACK.md "Web preview") |
| Localisation code | `flutter gen-l10n` (also runs on `flutter pub get`) |

Every widget test for a flow runs in English and Arabic and checks text direction (see `test/app_smoke_test.dart`).

## Rules
- Run the relevant checks before every commit; record real results in the PR and in PROGRESS.md.
- Never write "passed" for a check that was not executed; say "not run" and why.
- Tests accompany behaviour: every acceptance criterion in the Plane task needs at least one test or an explicit manual verification note.
- Business rules from CLAUDE.md (price order, special discount, points, stock, GPS thresholds) must have tests where this repo implements them.
- Re-run tests after resolving merge conflicts.
- Bugs get a regression test.
- Offline store in tests: use `testDatabase()` (`test/helpers/fakes.dart`, in-memory SQLite). In widget tests, await Drift directly only inside `tester.runAsync` (and close the database there); otherwise the test hangs. `MockWorld` (`test/helpers/mock_world.dart`) gives auth and sync against the mock BE behind a switchable network for offline scenarios.
