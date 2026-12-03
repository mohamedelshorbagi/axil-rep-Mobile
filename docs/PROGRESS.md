# Progress — axil-rep-Mobile

- Last updated: 2026-12-03
- Repository: axil-rep-Mobile (https://github.com/mohamedelshorbagi/axil-rep-Mobile)
- Source of truth for tasks: Plane project `axil-rep` (identifier `AXILR`)
- Status terms (identical in all five repos): Backlog, Ready for Development, In Progress, In Review, Changes Requested, Ready to Merge, Done, Blocked. A task is Completed only when its PR is merged into `dev`.

## Repository state
Repository has `dev` and the workflow documentation. The Flutter scaffold (AXILR-160) is on its task branch awaiting review. No CI yet. GitHub blocks force-push and deletion on `dev` only; PR-only is a team rule.

## Completed tasks
None.

## In progress
None.

## Waiting for review
| Plane ID | Task | Branch | State |
|---|---|---|---|
| AXILR-160 | Flutter project scaffold and pinned stack | feature/AXILR-160-flutter-scaffold | pushed with PR (URL in the Plane task) |

AXILR-160 results (2026-12-03): `flutter analyze` no issues; `flutter test` 2/2 passed (EN/LTR, AR/RTL); `flutter build apk --debug` built app-debug.apk (needed `kotlin.incremental=false` in android/gradle.properties for the Windows cross-drive Kotlin cache bug); `flutter test integration_test` not run (no device or emulator in the session).

## Blocked
- AXILR-44 waits for AXILR-42 ([BE] Authentication API, In Progress) and for AXILR-160 to merge.
- AXILR-99 waits for the [BE] company config API; AXILR-97 waits for the [BE/DB] sync endpoints.

## Merged PRs
None.

## Known issues
- Stack decisions D1-D7 approved on 2026-12-02; exact versions pinned by AXILR-160 (companion packages listed in STACK.md need the owner's confirmation in its PR). Location package not chosen.
- BRD/SRS not yet reconciled with the Plane backlog.
- Assumed items to confirm: medical rep GPS zone 200 m; offline conflict rule.
- GitHub CI is deferred by the owner; no automatic checks run yet.

## Pending tasks (all Backlog)
| Plane ID | Task | Story | Status |
|---|---|---|---|
| AXILR-44 | Field app: sign-in, role switch (medical/sales), secure session, app shell | S1.1 | Backlog |
| AXILR-99 | i18n and theming framework: EN/AR, RTL, per-company branding | S1.3 | Backlog |
| AXILR-107 | Sales rep delivery flow: today, deliveries, check-in, proof, pharmacy visit form | S4.3 | Backlog |
| AXILR-109 | Weekly plan builder with route options, offline draft and approval status | S6.2 | Backlog |
| AXILR-82 | Medical rep: today's visits, check-in, visit report, voice note, offline queue | S7.1 | Backlog |
| AXILR-112 | Offline deck presenter with per-slide timing and WhatsApp share | S7.2 | Backlog |
| AXILR-115 | Targets dashboard and expense submission with receipt photo | S8.2 | Backlog |
| AXILR-121 | Push registration, notification inbox and badges | S10.1 | Backlog |
| AXILR-97 | Field app offline store, sync queue, retry and sync status UI | S10.2 | Backlog |

## Next recommended tasks
Merge AXILR-160 first, then the tasks of story S1.1 for this repo (AXILR-44 Field app: sign-in, role switch (medical/sales), secure session, app shell), then the rest in story order. Respect dependencies: a DB schema task precedes its BE task, which precedes its client tasks.
