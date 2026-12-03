# Integration — axil-rep-Mobile

## How this repo connects to the others
Talks only to axil-rep-BE over REST. Never calls the database. Depends on BE endpoints for auth, config, plan, visit, delivery, deck, targets, expenses, notifications and sync. The pharmacy app is a separate repository; do not share code by copying: if shared code is needed, propose a Plane task.

Related repositories: axil-rep-BE (REST API).

## Rules
- Contracts are owned by the producing repo (DB owns schema, BE owns the API). A consumer task starts only after the producing task is merged to `dev`.
- Cross-repo work is split into one Plane task per repo (each with its own branch and PR). Never edit another repository as part of an ordinary task.
- Breaking a contract requires coordinated tasks in every affected repo before merge; note the order in the task descriptions.
- Per-company deployment: connection addresses, credentials and branding come from environment/configuration, never from source.

## Typical task dependency direction
DB schema task, then BE service task, then FE / Mobile / Mobile-ph screens.

## Mock backend (development only)
While BE endpoints are being built, the app can run against an in-app mock that answers with the same paths, status codes and JSON shapes as axil-rep-BE. Nothing leaves the device.

```bash
flutter run --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json
```

The demo flavor sets `USE_MOCK_API=true` (docs/FLAVORS.md). Any company flavor can also run on the mock with `--dart-define=USE_MOCK_API=true` instead of its defines file.

- Source: `lib/core/networking/mock/mock_backend.dart`. Demo accounts (medical rep, sales rep, both roles, and a district manager that the field app refuses) and their shared demo password are defined there. They are invented and work only in mock mode.
- Every screen shows a "Demo data" corner banner in mock mode.
- Release builds refuse `USE_MOCK_API` (`AppConfig` throws), so a store build can never ship the mock.
- Mocked today: `POST /auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/password/reset-request`, `/auth/password/set`, `GET /me`. Anything else returns 404.
- When a feature task needs an endpoint the BE has not merged yet, add a case to `MockBackend._route` that matches the BE OpenAPI contract, plus a test in `test/core/mock_backend_test.dart`. When the BE endpoint is merged, test against it with `--dart-define=API_BASE_URL=...`; the mock case can stay for demos.
