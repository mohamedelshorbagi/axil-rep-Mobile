## Plane Task
AXILR-109 — https://app.plane.so/axil-rep/browse/AXILR-109/

## Summary
The Plan tab lets a medical rep build next week's visit plan (Sunday to Thursday) and send it to their manager. The rep can:
- start from a route option the BE proposes, or build the plan from scratch;
- edit each day;
- explain every visit outside a doctor's allowed hours;
- submit the plan, online or offline.

The plan status (draft, waiting, approved, sent back with the manager's reason) is always visible. This was built against the mock backend: the [BE] weekly plan endpoints are not built yet, so the `plans` contract in INTEGRATION.md is a proposal.

## Changes
- Plan models (`lib/features/plan/data/plan_models.dart`):
  - `WeekPlan`, `PlanDay` (field, training, leave or meeting day), `PlanVisit`, `PlanAccount` (doctor or pharmacy with allowed hours) and `RouteOption`;
  - helpers for the off-hours check, missing reasons and the working-week dates.
- `PlanRepository`:
  - doctors come from the sync pull (`account` records) and the plan status from `plan` records;
  - the draft is kept in a new Drift `plan_drafts` table (schema version 3, with a migration; cleared on sign-out);
  - submit goes through the sync queue as `plan.submit`, so a plan built offline is sent when the phone is back online;
  - route options come from `GET plans/options` and need a connection.
- `PlanCubit`: picks what to show, in this order: the draft, a plan waiting to be sent, the server plan, or nothing. It also handles the edits (day type, add, remove with undo, change time, reason) and refuses to submit an empty plan or one with an unexplained off-hours visit. An approved plan is locked.
- Screens:
  - Plan (status banner, week stats, days, Edit, Submit or Submit again);
  - route options;
  - day editor;
  - review (reason field for each off-hours visit).
- Mock backend (`mock_plans.dart`):
  - demo doctors and a pharmacy with allowed hours;
  - two route options;
  - demo buttons (mock mode only) for the manager to approve or send back.
- EN/AR strings; Arabic names and specialties come from the account data.
- `docs/INTEGRATION.md`: proposed weekly plan contract.
- `docs/PROGRESS.md`: AXILR-109 entry.

## Testing
- `flutter analyze`: no issues.
- `flutter test`: 114/114 passed (12 new):
  - models: week dates, off-hours and reasons, day types, JSON round trip, time parsing, Arabic names;
  - full app: route option to draft to review with reason to submit to approved and locked;
  - offline: a plan built offline is kept and sent after reconnecting;
  - sent back: the reason is shown and the plan can be submitted again;
  - route options offline show a clear message;
  - Arabic/RTL.
- `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json`: built.
- Manual check in the web preview:
  - Plan tab, then Automatic options, then Use this option;
  - in Review, Submit stays disabled until the off-hours reason is filled;
  - after submitting, the status shows "Waiting for your manager";
  - after the demo approve, the status shows "Approved. Locked for editing."
- Not run: integration tests (no device or emulator).

## Dependencies
- [BE] weekly plan endpoints (not built yet): the contract in INTEGRATION.md is a proposal.
- Uses the offline sync queue of AXILR-97 (merged).
- No new packages.

## Known Issues
- The manager editing a plan (MR-12) is left to AXILR-82.
- Copy last week and the three-week view are left to AXILR-138.
- The mock backend keeps its data only while the app runs: after a restart, sign out and in again to pull the demo doctors.

## Acceptance Criteria
- [x] Offline draft (kept on the phone; submit is queued and sent later)
- [x] Submit
- [x] Approval status visible (draft, waiting, approved, sent back with reason)
- [x] Off-hours visits flagged (marked in the editor; a reason is required before submitting)
- [x] Widget tests
- [ ] Verified against the real [BE] weekly plan endpoints (not built yet)

🤖 Generated with [Claude Code](https://claude.com/claude-code)
