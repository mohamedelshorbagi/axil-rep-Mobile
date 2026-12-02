# Progress — axil-rep-Mobile

- Last updated: 2026-12-03
- Repository: axil-rep-Mobile (https://github.com/mohamedelshorbagi/axil-rep-Mobile)
- Source of truth for tasks: Plane project `axil-rep` (identifier `AXILR`)
- Status terms (identical in all five repos): Backlog, Ready for Development, In Progress, In Review, Changes Requested, Ready to Merge, Done, Blocked. A task is Completed only when its PR is merged into `dev`.

## Repository state
Repository has `dev` (initial commit) and the workflow documentation. No code, no scaffold, no CI yet. GitHub blocks force-push and deletion on `dev` only; PR-only is a team rule.

## Completed tasks
None.

## In progress
None.

## Waiting for review
None.

## Blocked
None recorded. All tasks are blocked in practice until the repository has `dev` and the stack is approved.

## Merged PRs
None.

## Known issues
- Stack decisions D1-D7 approved on 2026-12-02; package versions are pinned by the scaffold task. Items marked proposed in STACK.md still need confirmation.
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
Foundation first, after the scaffold/stack approval and `dev` exist: the tasks of story S1.1 for this repo (AXILR-44 Field app: sign-in, role switch (medical/sales), secure session, app shell), then the rest in story order. Respect dependencies: a DB schema task precedes its BE task, which precedes its client tasks.
