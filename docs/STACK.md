# Stack — axil-rep-Mobile

Status date: 2026-12-02. The repository has no code yet, so nothing below has been installed or run.

## Technology table
| Item | Choice | Version / status |
|---|---|---|
| Framework | Flutter (stable channel) | the Flutter docs list 3.47 as released 12 Aug 2026; exact version and its bundled Dart are pinned from `flutter --version` at scaffold |
| State management | flutter_bloc | decided (D6); version pinned at scaffold |
| Local storage / offline queue | Drift (SQLite) | decided (D6); version pinned at scaffold |
| Push | firebase_messaging (FCM) | decided (D6); one Firebase project per company |
| Maps / GPS | google_maps_flutter plus a location package | decided (D5); location package not chosen |
| Secure storage | platform secure storage package | decided (defaults accepted 2026-12-03) |
| Tests | flutter_test and integration_test | decided (defaults accepted 2026-12-03) |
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
On 2026-12-03 the project owner accepted every item Claude had proposed. GitHub CI is deferred: no workflow files are added until the owner asks. Still open: the first SMS provider, the background job library (BE), and exact package versions, which the scaffold task pins.

## Version policy
- "Verified" means checked against the package registry or the vendor's support page on 2026-12-02.
- NuGet and pub.dev could not be reached from the session that wrote this file, so those package versions are NOT recorded here. The scaffold task must read the exact versions from the package manager, record them in this file, and have them confirmed in its PR.
- Never copy a version from memory.

## Verification commands
Recorded here by the scaffold task once the project exists. Never claim a check passed unless it was run.
