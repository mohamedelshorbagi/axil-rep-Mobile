# Stack — axil-rep-Mobile

Status date: 2026-12-02. The repository is empty: nothing is installed or verified yet. No version below may be assumed.

## Approved baseline
Flutter (Dart). Flutter/Dart versions, state management, local database, maps/GPS, secure storage and push packages are NOT yet approved.

## Technology table
| Item | Choice | Version / status |
|---|---|---|
| Framework | Flutter | version TBD (Phase 2) |
| Language | Dart | version TBD |
| State management | not selected | needs approval |
| Local offline store | not selected | needs approval |
| Maps / GPS | not selected | needs approval |
| Push notifications | not selected (FCM was mentioned, not approved) | needs approval |
| Test tooling | not selected | needs approval |

## Rules
- "TBD" or "needs approval" means NOT approved: do not install, import or reference it.
- Versions are recorded here only after being verified from the actual project files (lock files, SDK/tool output). Never copy a version from memory.
- Every new dependency needs a Plane task or an explicit approval, an entry in this file, and a stated reason.
- Approved dependencies: none yet (the repository has no commits beyond the initial setup).

## Decisions still open (Phase 2 technology selection)
Versions, libraries, test tooling, CI, hosting and auth approach. Hosting on GCP was mentioned in earlier discussion but has not been approved.

## Verification commands
`flutter analyze` and `flutter test` are the standard Flutter commands; `flutter build` for release builds. They only apply once the project is scaffolded; record the real commands in this file when it is.
