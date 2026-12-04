## Plane Task
AXILR-161 — https://app.plane.so/axil-rep/browse/AXILR-161/

## Summary
Adds a development-only web preview. The field app runs in a browser against the mock backend, so screens can be checked without an emulator. It is not a shipping target: the store apps stay Android and iOS.

## Changes
- `web/` added with `flutter create --platforms web`. It uses the neutral name "Field app" and no company branding.
- Drift runs in the browser from `web/sqlite3.wasm` (sqlite3 3.9.2) and `web/drift_worker.js` (drift 2.35.4). Both files come from the packages' official GitHub releases and are pinned in STACK.md.
- `SyncDatabase.onDevice()` passes `DriftWebOptions`. Android and iOS are unchanged.
- The debug banner is hidden in mock mode, so the "Demo data" ribbon and the sync icon stay visible.
- `analysis_options.yaml` excludes `web/**`.
- Docs:
  - TESTING.md: web preview command.
  - STACK.md: web files and their versions.
  - PROGRESS.md: AXILR-161 entry and merged PR #11.

## Testing
- `flutter analyze`: no issues.
- `flutter test`: 83/83 passed.
- `flutter build web --dart-define-from-file=flavors/demo/dart_defines.json`: built.
- Manual check: ran `flutter run -d web-server --web-port 8090 --web-hostname localhost --dart-define-from-file=flavors/demo/dart_defines.json`, signed in with a demo account, and the medical tabs showed.

## Dependencies
None. No new packages were added; the two web files belong to packages that are already pinned.

## Known Issues
- When the drift or sqlite3 package is upgraded, both web files must be replaced with the matching versions (see STACK.md).
- Integration tests are still not run (no device or emulator).

## Acceptance Criteria
- [x] The app runs in a browser against the mock backend
- [x] The offline store works in the browser (IndexedDB through drift's WASM build)
- [x] No change to Android/iOS behaviour; all tests pass
- [x] Docs explain how to run it and which file versions it needs

🤖 Generated with [Claude Code](https://claude.com/claude-code)
