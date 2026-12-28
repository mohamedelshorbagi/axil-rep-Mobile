# Progress — axil-rep-Mobile

- Last updated: 2026-12-10
- Repository: axil-rep-Mobile (https://github.com/mohamedelshorbagi/axil-rep-Mobile)
- Source of truth for tasks: Plane project `axil-rep` (identifier `AXILR`)
- Status terms (identical in all five repos): Backlog, Ready for Development, In Progress, In Review, Changes Requested, Ready to Merge, Done, Blocked. A task is Completed only when its PR is merged into `dev`.

## Repository state
Repository has `dev`, the workflow documentation and the Flutter scaffold (AXILR-160, merged), and sign-in with the role-based shell plus a mock backend mode (AXILR-44, merged), per-company build flavors (AXILR-154, merged), and the offline store with sync queue and sync centre against the mock backend (AXILR-97, merged, Blocked until the real BE sync endpoints exist), a development-only web preview (AXILR-161, merged), and company branding with per-role theme and EN/AR language switch (AXILR-99, merged, Blocked until the real BE config API exists), and the weekly plan builder against the mock backend (AXILR-109, merged, Blocked until the real BE plan endpoints exist), and the medical rep day with Today, GPS check-in, visit report and voice notes against the mock backend (AXILR-82, merged, Blocked until the real BE visit service exists), and the plan extras: three-week view, copy week and the manager change notice (AXILR-138, merged, Blocked until the real BE G6 endpoints exist), and the visit extras: product rating, joint visit, doctor requests, reminders and Follow-ups (AXILR-136, merged, Blocked until the real [BE] AXILR-135 and [DB] AXILR-134 exist), and the sales rep day: Today, deliveries with check-in and proof photo, pharmacies and the pharmacy visit form (AXILR-107, merged, Blocked until the real [BE] AXILR-69 and [DB] AXILR-106 exist), and the sales rep's orders on behalf of pharmacies, expired-stock returns and the Returns tab (AXILR-133, merged, Blocked until the real [BE] AXILR-132 exists), and shelf counts and a shelf photo on the sales rep's pharmacy visit (AXILR-131, merged, Blocked until the real [BE] AXILR-130 exists), and the field design kit with the prototype look on the existing screens (AXILR-167, merged, Done), and the offline deck presenter with per-slide timing (AXILR-112, merged, Blocked until the real BE deck library exists), and My samples, samples with signature and the visit summary (AXILR-169, merged, Blocked until a BE samples service exists), and visit history and the linked pharmacy visit (AXILR-170, merged, Blocked until a BE visit history endpoint exists), and My targets and expenses with receipt photo (AXILR-115, merged, Blocked until the real BE targets and expenses endpoints exist), and push registration, the notification inbox and badges (AXILR-121, merged, Blocked until the real BE notification service exists), and the Plan tab with last, this and next week tabs as in the prototype (AXILR-179, merged, Blocked until the real BE weekly plan endpoints exist), and a demo APK on the mock backend without the "Demo data" ribbon (AXILR-180, merged, Done). No CI yet. GitHub blocks force-push and deletion on `dev` only; PR-only is a team rule.

## Completed tasks
| Plane ID | Task | Merged |
|---|---|---|
| AXILR-160 | Flutter project scaffold and pinned stack | 2026-12-03, PR #4, merge commit b75a683 |
| AXILR-44 | Field app: sign-in, role switch, secure session, app shell | 2026-12-03, PR #6, merge commit 6a96092 |
| AXILR-154 | Per-company build flavors (app id, name, icon, API URL, Firebase, Maps) | 2026-12-03, PR #8, merge commit 5dd7fec |
| AXILR-161 | Web preview of the field app (development only) | 2026-12-04, PR #12, merge commit 8cea248 |
| AXILR-167 | Field app design kit and prototype look on existing screens | 2026-12-08, PR #28, merge commit 5e8d6d7 |
| AXILR-180 | Demo APK on the mock backend without the "Demo data" ribbon | 2026-12-10, PR #41, merge commit 7c2ffba |

AXILR-160 results (2026-12-03): `flutter analyze` no issues; `flutter test` 2/2 passed (EN/LTR, AR/RTL); `flutter build apk --debug` built app-debug.apk (needed `kotlin.incremental=false` in android/gradle.properties for the Windows cross-drive Kotlin cache bug); `flutter test integration_test` not run (no device or emulator in the session); iOS build not run (needs macOS).

AXILR-44: sign-in against BE /auth/login and /me, session in platform secure storage (restores offline, dropped when the refresh token expires), role-based tabs (medical: Today, Plan, Doctors, Samples, More; sales: Today, Pharmacies, Deliveries, Returns, More), role switch for users with both roles, sign-out that clears the device first. API base URL from --dart-define API_BASE_URL. Mock backend mode added on the same branch at the owner's request (`--dart-define=USE_MOCK_API=true`, demo accounts, "Demo data" banner, refused in release builds; see INTEGRATION.md). Checks 2026-12-03: `flutter analyze` no issues; `flutter test` 36/36 passed (incl. Arabic/RTL). Not run: integration test (no device/emulator). `flutter build apk --debug --dart-define=USE_MOCK_API=true` built app-debug.apk. Not done: theme per role (waits for AXILR-99 branding), access-token refresh on 401, SecureSessionStore unit test.

AXILR-154: Every `flavors/<name>/` folder with a `flavor.properties` becomes an Android product flavor (app id, launcher name, Maps key, optional icon and release key); only the neutral `flavors/demo` is committed, the rest is git-ignored. App settings (API address, mock mode, Firebase project) come from `flavors/<name>/dart_defines.json`; new `FirebaseSettings` refuses a half-filled Firebase set. iOS reads bundle id, display name and Maps key from a git-ignored `ios/Flutter/Company.xcconfig`. Build guide for Play Store and App Store in FLAVORS.md. Checks 2026-12-03: `flutter analyze` no issues; `flutter test` 40/40 passed; `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` built app-demo-debug.apk (aapt2: package com.axilrep.demo, label "AXIL REP Demo"); a temporary git-ignored flavor built with its own id, Arabic label and Maps key, then was deleted. Not run: iOS build (needs macOS), integration test (no device). Release builds: Android lint crashed on JDK 17 (`List.removeLast`, pre-existing on `dev` too); with JDK 21 (`flutter config --jdk-dir`, now required in STACK.md) `flutter build apk --release` and `flutter build appbundle --release` both built for a temporary flavor with lint on.

AXILR-161 (merged 2026-12-04, PR #12): adds the Flutter web platform so the app runs in a browser against the mock backend (`flutter run -d web-server --web-port 8090 --web-hostname localhost --dart-define-from-file=flavors/demo/dart_defines.json`). Drift runs in the browser from `web/sqlite3.wasm` (sqlite3 3.9.2) and `web/drift_worker.js` (drift 2.35.4), downloaded from the packages' official GitHub releases and pinned in STACK.md. The debug banner is hidden in mock mode so the "Demo data" ribbon and the sync icon stay visible. Not a shipping target; store apps stay Android and iOS. Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 83/83 passed; `flutter build web --dart-define-from-file=flavors/demo/dart_defines.json` built; signed in with a demo account in the browser and the medical tabs showed.

AXILR-167 (merged 2026-12-08, PR #28, merge commit 5e8d6d7; Plane Done, no BE dependency): Palette as a theme extension (`lib/core/theme/field_palette.dart`, product default = the prototype's mint set when the company sets no colour, otherwise derived from the company colour per role), theme rebuilt on it (cards 24, buttons 16, fields 14), and the shared kit in `lib/shared/widgets`: FieldCard, SectionHeader, HeroCard/HeroSurface/ProgressRing, StatusChip, InfoBanner, MenuRow/MenuList/IconBox, InitialsAvatar, StatTiles, RoundIconButton, EmptyState, FieldTabBar, GreetingHeader. Restyled: floating tab bar, both Today tabs (greeting, progress hero, next visit, stops), More, sign-in hero, Pharmacies, Returns, plan status banners, permission and missing-photo warnings as banners, order/delivery/return status chips in the prototype colours. Checks 2026-12-08: `dart format` clean; `flutter analyze` no issues; `flutter test` 178/178 passed (12 new kit tests, EN and AR/RTL); `flutter build apk --debug --flavor demo` built app-demo-debug.apk; web preview checked in EN and AR for both roles. Not run: integration tests (no device or emulator). The plan editor, visit and sync centre screens take the new theme (colours, corners, buttons, fields) and the visit screen uses the warning banner; they do not yet use the other kit components. The quantity stepper is the existing shared `QtyStepper` (AXILR-131).

AXILR-180 (merged 2026-12-10, PR #41, merge commit 7c2ffba; Plane Done, no BE dependency; at the owner's request, for demos on a phone): Mock mode no longer shows the red "Demo data" corner ribbon (the `mockBanner` string is gone); the flag `FieldApp.showMockBanner` is now `mockMode` and still turns on the demo buttons. Flutter's DEBUG ribbon stays hidden in mock mode. Demo APK: `flutter build apk --profile --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` (FLAVORS.md). Profile, because the app refuses `USE_MOCK_API` in release builds; compiled ahead of time, so it runs like a release build. Signed with the debug key. Output `build/app/outputs/flutter-apk/app-demo-profile.apk`, not committed. Checks 2026-12-10: `dart format` clean; `flutter analyze` no issues; `flutter test` 237/237 passed (`mock_mode_test.dart` now checks that no ribbon shows in EN and AR); the profile APK built (93 MB; aapt: package com.axilrep.demo, label "AXIL REP Demo", minSdk 24, arm64-v8a, armeabi-v7a, x86_64). Not run: install on a device (none connected).

## In progress
None.

## Merged but not Done
- AXILR-179 [Mobile] Plan tab with last, this and next week tabs as in the prototype (MR-01): merged 2026-12-10, PR #39, merge commit 82cd326; Plane status Blocked until verified against the real [BE] weekly plan endpoints. Follow-up to AXILR-109 and AXILR-138 at the owner's request. Built against the mock backend; the per-visit `state` in the plan record is a proposal in INTEGRATION.md. No new packages, no schema change.
  - The Plan tab has a "Week N plan" title and three tabs, Last week, This week and Next week, each with its dates; it opens on Next week. The separate Three weeks screen is gone.
  - Last week: a closed banner with visits done of the total and missed with a reason. This week: approved and locked, today's date filled and a Today chip. Next week: the empty state with Automatic options, Copy this week and Build from scratch, or the plan's status, the manager's change and Edit / Submit as before.
  - Every week shows visits, km (straight line between stops) and off-hours, and its days as rows with a date box, visit count, done count (past weeks) or km (next week), and the first three doctors. Training, leave and meeting days show their type.
  - Tapping a day opens the day sheet: each visit with its number, time, specialty and Done, Missed (with the reason) or Next; Edit day opens the editor on that day while next week can still be edited.
  - Week dates read "6–10 Dec", or "Nov 29 – Dec 3" across months.
  - Checks 2026-12-10: `dart format` clean; `flutter analyze` no issues; `flutter test` 237/237 passed (plan tests: the week tabs with last week's done and missed counts and day sheet, next week's day sheet with Edit day, the tabs in Arabic/RTL); web preview (mock backend) checked: the three tabs, today's row, the day sheet with Next, a copied draft with km and Edit / Submit. Not run: integration tests (no device or emulator).
- AXILR-121 [Mobile] Push registration, notification inbox and badges: merged 2026-12-09, PR #37, merge commit 1e05c96; Plane status Blocked until verified against the real [BE] notification service. Built against the mock backend; the notification contract in INTEGRATION.md is a proposal. No new packages (firebase_core and firebase_messaging were already approved and pinned, D6), no schema change.
  - Push registration (F-04 ticket source): after sign-in the app asks for the notification permission and registers with the company's own Firebase project (`FirebaseSettings` from the flavor, AXILR-154); the Firebase push id is queued as `device.register`, again when it changes, so it is sent when there is signal. A refused permission or a build without Firebase (the demo flavor, web) has no push and the inbox still fills from sync. The push id is never logged.
  - A notification received while the app is open starts a sync; a tapped one also opens the inbox.
  - Notification inbox (F-03): a bell with the unread count in the top bar on every tab, and a Notifications row with the count in More. Pulled `notification` records of the active role, newest first, with tone colour, age (just now, minutes, hours, yesterday, date) and an unread dot. Tapping one marks it read (queued `notification.read`, so offline too) and opens what it is about: a past doctor visit, the Plan, Deliveries or Returns tab, Expenses or My targets. Mark all as read.
  - New: `lib/core/push` (`PushService`, `FirebasePushService`, `NoPushService`), `lib/features/notifications` (models, `NotificationRepository`, inbox screen and bell); mock `mock_notifications.dart` (four medical and three sales notifications).
  - Checks 2026-12-09: `dart format` clean; `flutter analyze` no issues; `flutter test` 236/236 passed (9 new in `test/features/notifications/notifications_test.dart`: 3 unit tests for parsing, the inbox and the age; 6 widget tests for push registration offline then sent, a refused permission, reading offline then synced with the visit and expense links, the sales Deliveries link, a tapped push and Arabic/RTL); `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` built; web preview (mock backend) checked: bell badge, inbox, visit link, badge after reading. Not run: integration tests (no device or emulator); real push on a device (needs a company Firebase project).
- AXILR-115 [Mobile] My targets and expenses with receipt photo, both roles: merged 2026-12-09, PR #36, merge commit 2b1e49f; Plane status Blocked until verified against the real [BE] targets and expenses endpoints. Built against the mock backend; the targets and expenses contract in INTEGRATION.md is a proposal. No new packages (image_picker was already approved), no schema change.
  - My targets (F-05), from More: this month's targets for the active role (medical rep: visits, doctor coverage, Class A visits, linked pharmacy sales; sales rep: net sales value), each with actual / goal, a progress bar, percent achieved and the days left in the month. Read only; no target alerts (V1). Pulled `target` records; only the latest month is shown.
  - The sales rep's Today shows the month's sales target as a card that opens My targets.
  - Expenses (F-06), from More: each expense with type, amount, day and status (Waiting to send, Waiting for approval, Approved, Sent back with the manager's reason). Paid back outside the app.
  - New expense (F-07): type, amount (EGP, up to two decimals, 0.01 to 100,000), day (today or up to 60 days back), optional note and a required receipt photo (camera asked just in time; denial handled). Queued as `expense.create` with the photo, so it works offline.
  - New: `lib/features/work` (models, `WorkRepository`, `NewExpenseCubit`, screens) and `WorkServices` passed to the app; mock `mock_work.dart`.
  - Checks 2026-12-09: `dart format` clean; `flutter analyze` no issues; `flutter test` 227/227 passed (7 new in `test/features/work/work_test.dart`: 3 unit tests for targets, expenses and the amount; 4 widget tests for the medical rep's targets, the sales rep's Today target, an expense with receipt offline then sent, and Arabic/RTL); web preview (mock backend) checked: My targets, Expenses, New expense validation. Not run: integration tests (no device or emulator); the camera on a device.
- AXILR-170 [Mobile] Medical rep visit history and linked pharmacy visit: merged 2026-12-09, PR #35, merge commit 097b5ff; Plane status Blocked until verified against a [BE] visit history endpoint (no BE task yet). Built against the mock backend; the contract additions in INTEGRATION.md are a proposal. No new packages, no schema change.
  - Visit history (MR-14), from More: every doctor visit (pulled `visit_history` and visits finished on the phone), grouped by day, newest first, with a period filter (all, last 7 days, last 30 days), a search by doctor name and a count. Each row shows the doctor, time and products, and Synced or Waiting to sync. A row opens the past visit details (AXILR-171). Works offline.
  - Linked pharmacy visit (MR-13): tapping a linked pharmacy on a doctor's profile opens a visit to it with "Linked to" and the doctors under the title. After check-in it shows Products available (a count per product, 0 = not on the shelf) and Pharmacist feedback in place of presentations, ratings, samples and the doctor's feedback; the check-in reads "from the pharmacy". Finish needs no product. The counts go with `visit.report` as `availability`.
  - Checks 2026-12-09: `dart format` clean; `flutter analyze` no issues; `flutter test` 220/220 passed (3 new in `test/features/doctors/visit_history_test.dart`: history with filters, search and opening a visit; a linked pharmacy visit offline then sent; Arabic/RTL); web preview (mock backend) checked: history and the pharmacy visit. Not run: integration tests (no device or emulator).
- AXILR-169 [Mobile] Medical rep My samples, samples with signature in the visit and visit summary: merged 2026-12-09, PR #34, merge commit db711a3; Plane status Blocked until verified against a [BE] samples service (no BE task yet). Built against the mock backend; the samples contract in INTEGRATION.md is a proposal. No new packages, no schema change.
  - My samples (MR-16), the medical rep's Samples tab:
    - units left of the allocation, with given and in the bag;
    - a warning for products running low (under 15 % left);
    - each product with batch, expiry and what is left;
    - recent handouts, signed, or "On the phone" until the office counts them;
    - Request more samples (product, units, note), queued as `samples.request` and shown as waiting for the manager.
  - The bag is the pulled `sample_bag` records less the samples of visits finished on the phone that no pulled `sample_handout` covers yet, so it is right offline and never below zero.
  - Visit (MR-08) gets Samples given:
    - Add product picks from the bag;
    - each row shows what is left after this visit;
    - the stepper and a typed quantity stop at what the bag holds.
    - The doctor signs on a pad (Collect). A doctor visit with samples cannot finish without the signature, and a change after signing needs a new one.
    - Samples and the signature strokes go with `visit.report`.
  - Visit summary (MR-11) replaces the visit after Finish: time in the clinic and check-in, products presented, sample units and the signature, voice notes, and Back to today.
  - A visit finished on the phone shows its samples in its past visit details (AXILR-171).
  - New: `combineLatest` helper (`lib/core/util`); `QtyStepper` gains an optional `max`.
  - Checks 2026-12-09: `dart format` clean; `flutter analyze` no issues; `flutter test` 217/217 passed (7 new in `test/features/samples/samples_test.dart`: 4 unit tests for the bag balance, handouts and the visit record, 3 widget tests for samples with signature offline then sent, the bag and a request offline, and Arabic/RTL; the visit flow tests now go through the summary); web preview (mock backend) checked: My samples and Samples given. Not run: integration tests (no device or emulator).
- AXILR-112 [Mobile] Offline deck presenter with per-slide timing and WhatsApp share: merged 2026-12-08, PR #33, merge commit 784f33d; Plane status Blocked until verified against the real [BE] deck library. Built against the mock backend; the deck contract in INTEGRATION.md is a proposal. No new packages, no schema change.
  - Decks are pulled at sync as `deck` records (product, name, slides with title and subtitle in each language) and kept in the local store, so they present without a connection.
  - The visit report (MR-08) has a Presentations section: each deck on the phone with its slide count and a Present button. Once presented it shows "Presented · m:ss".
  - The player (MR-09) shows one slide at a time with the deck name and position, a timer for the slide on screen, dots, Back/Next/Finish and swipe (mirrored in Arabic). Closing early keeps the time so far.
  - The seconds on each slide go into the visit (`slideSeconds`, added up if a deck is shown twice) and are sent with `visit.report`. Presenting a deck ticks its product as presented (it still needs stars); unticking the product drops its slide times. A visit finished on the phone shows them as bars in its past visit details (AXILR-171).
  - Checks 2026-12-08: `dart format` clean; `flutter analyze` no issues; `flutter test` 210/210 passed (9 new in `test/features/decks/deck_player_test.dart`: 3 unit tests, 3 player widget tests incl. Arabic/RTL, 3 visit widget tests incl. offline then sent and Arabic/RTL); web preview (mock backend) checked. Not run: integration tests (no device or emulator).
- AXILR-171 Doctor request screen (MR-10) and past visit details (MR-17), follow-up to AXILR-168: merged 2026-12-08, PR #31, merge commit 219bd3b; Plane status Blocked until verified against the real [BE] AXILR-135 doctor requests and BE endpoints for visit history details, joint visits and marketing requests (no BE task yet). Follow-up to AXILR-168 at the owner's request. Built against the mock backend; the contract additions in INTEGRATION.md are proposals. No new packages, no schema change.
  - Past visit details (MR-17): tapping one of the last visits on the profile opens it. It shows:
    - the check-in line (time, distance, minutes in the clinic);
    - Products presented, each with the doctor's stars and the time per slide as bars;
    - Samples given (quantity per product, signed by the doctor);
    - Feedback with the rep's note and what the doctor asked for;
    - the voice note's length.
    Every part is optional, so an older record still opens. A visit finished on the phone shows its check-in, products with stars, note, request and voice note length; its samples come with AXILR-169 and its slide times with the deck player (AXILR-112).
  - Doctor request (MR-10): the profile's Request button, next to Start visit, opens it with three types:
    - Normal: what the doctor asked for, kept as an open request shown at the next visit (`doctor.request`);
    - My manager: a joint visit with a day and time, sent to the manager (`doctor.jointVisit`);
    - Marketing: type, products, estimated cost, date and purpose, for the manager to approve (`marketing.request`).
    All three are queued, so they work offline. The profile shows a waiting joint visit or marketing request as a banner, and a Normal request as an open request even before it is sent.
  - New kit widgets: `SlideTimeBars` and `StarRating` (`lib/shared/widgets/slide_time_bars.dart`).
  - Checks 2026-12-08: `dart format` clean; `flutter analyze` no issues; `flutter test` 201/201 passed (10 new: 6 widget tests in `doctor_request_flow_test.dart` incl. Arabic/RTL, 3 unit tests, 1 kit test); web preview (mock backend) checked: past visit details and the Marketing form with its errors. Not run: integration tests (no device or emulator).
- AXILR-168 My doctors list and doctor profile (MR-05/06): merged 2026-12-08, PR #30, merge commit 2767e1d; Plane status Blocked until verified against a real [BE] doctor service (no BE task exists yet). Built against the mock backend: there is no [BE] doctor service task yet, so the My doctors contract in INTEGRATION.md is a proposal. No new packages, no schema change.
  - My doctors (MR-05) is the Doctors tab. It shows the number of doctors and their areas, a search by name, clinic or area, and class and specialty filters. Each row shows the doctor with their specialty and class. Suggest a doctor (+) asks for the name, specialty and clinic or area; the suggestion then shows as waiting for the manager.
  - The doctor profile (MR-06) shows:
    - title, specialty and class, the address and the allowed visiting hours;
    - the profile facts: title, university staff, patients a day, patient class, prescriber, visit class, area, governorate and phone;
    - the linked pharmacies, the open doctor requests and the last five visits (the office's history plus visits finished on the phone).
  - Suggest a change edits the title, staff, patients, patient classes, prescriber, phone and linked pharmacies. Only what changed is sent; with no change, nothing is sent. The profile then shows the suggestion as waiting for the manager.
  - Start visit opens the doctor's planned visit for today, or an unplanned one.
  - Suggestions are queued (`doctor.change`, `doctor.suggest`), so they work offline and are never sent twice. The visit opener is now shared by Today and the profile (`lib/features/visits/view/open_visit.dart`). New kit widgets: `FactGrid` and `ChipFilterBar`.
  - Checks 2026-12-08:
    - `dart format`: clean.
    - `flutter analyze`: no issues.
    - `flutter test`: 191/191 passed, including 13 new tests: 6 widget tests (list with search and filters, profile, a change offline then sent, a suggested doctor, Start visit, Arabic/RTL), 5 unit tests and 2 kit tests.
    - `flutter build apk --debug --flavor demo`: built.
    - Web preview checked in Arabic: list, profile, the change sheet.
    - Not run: integration tests (no device or emulator).
- AXILR-131 G3 Pharmacy visit availability, quantity and photo capture: merged 2026-12-05, PR #26, merge commit 47ed6a5; Plane status Blocked until verified against the real [BE] AXILR-130 (same rule as AXILR-133). Built against the mock backend because its dependency [BE] AXILR-130 is in Backlog, so the availability contract in INTEGRATION.md is a proposal. No new packages, no schema change.
  - The pharmacy visit form now lists the products: the ones the pharmacy stocks come first, each showing its last count and date. For each product the rep sets the packs on the shelf with − / + or types the number. "–" means not counted and 0 means not on the shelf. The rep can also take an optional shelf photo; a refused camera is explained and the visit still saves.
  - The counts and photo go with `pharmacy_visit.report` (`availability`, `photo`, `mime`), so they work offline and are never sent twice. A finished visit's counts update the pharmacy's stock and stale-stock suggestions at once, also offline.
  - The order screen's stepper moved to a shared `QtyStepper` widget used by both screens.
  - Checks 2026-12-05:
    - `flutter analyze`: no issues.
    - `dart format`: no changes.
    - `flutter test`: 166/166 passed. New tests cover shelf counts and photo saved offline and synced, the stock updated at once, a refused camera, Arabic/RTL, and parsing and merging of the counts.
    - `flutter build apk --debug --flavor demo`: built.
    - Not run: the integration tests (no device or emulator).
- AXILR-133 G4 Sales rep order-on-behalf and return screens: merged 2026-12-05, PR #24, merge commit abf32f1; Plane status Blocked until verified against the real [BE] AXILR-132 (same rule as AXILR-107). Built against the mock backend: its dependency [BE] AXILR-132 is Backlog, so the order and return contract in INTEGRATION.md is a proposal. No new packages, no schema change.
  - Order on behalf (SR-04): from a pharmacy's page, the rep sets packs per product (steppers, or tap the number to type it), picks cash on delivery or credit, sees an estimated total before the cash discount, and sends it to tele sales. The app sends no price: the BE prices every order.
  - Expired-stock return (SR-05): from a pharmacy's page or the Returns tab (pick the pharmacy first). It asks for the product, packs (1 to 9999), expiry month, batch number and an optional photo of the packs, and says what is missing. A refused camera is explained.
  - Returns tab (SR-08): every return with its number, pharmacy, expiry and batch, and status (waiting to send, waiting for approval, approved with "replacement on the next delivery", rejected with the reason). The pharmacy page also lists that pharmacy's orders (number, packs, payment, the BE's total, status) and returns.
  - Both are queued (`order.create`, `return.create`) with client IDs and `onBehalf: true`, so they work offline and are never sent twice; the screens overlay the queue on the pulled `order` and `return` records. Products gain `price` and `discountPct` for the estimate.
  - Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 161/161 passed (9 new: 4 widget tests for an order offline then synced and priced, the Returns tab with a checked return offline then synced and a refused camera, a return with its photo from the pharmacy page, Arabic/RTL; 5 unit tests for product prices, the estimate, parsing, the queue overlay and the return checks). Not run: integration test `integration_test/order_return_test.dart` (no device or emulator); the web preview check. The demo debug APK built.
- AXILR-107 Sales rep delivery flow: today, deliveries, check-in, proof, pharmacy visit form: merged 2026-12-04, PR #22, merge commit 48e27de; Plane status Blocked until verified against the real [BE] AXILR-69 and [DB] AXILR-106 (same rule as AXILR-82). Built against the mock backend: its dependencies [BE] AXILR-69 and [DB] AXILR-106 are Backlog, so the delivery contract in INTEGRATION.md is a proposal. New package approved by the owner on 2026-12-04 and pinned in STACK.md: image_picker 1.2.4 (opens the phone's own camera for the proof-of-delivery photo; iOS camera permission text added). For the sales role:
  - Today (SR-01) shows delivery progress, today's deliveries and up to three suggested pharmacies to visit (stock not updated for 2 days or more, or no visit for 7 days or more; most overdue first; not ones visited today).
  - Deliveries (SR-02..SR-05) lists the day's orders with status, products, total and payment method. Start moves a preparing order to on the way. Check-in and deliver uses the shared check-in panel with the 50 m zone (company config `rules.deliveryCheckInRadiusM`): farther needs a reason and is flagged, refused or no location is explained. A proof photo is required before Confirm delivery; a refused camera is explained. There is no cash collected step (decision 2026-12-03).
  - Pharmacies (SR-06..SR-09) has a search, and each pharmacy shows its contact, phone, best time and stock (low stock in red, last update date). The pharmacy visit form has check-in, three checks (products displayed, stock checked, offer explained) and a note.
  - Everything is queued (`delivery.start`, `delivery.checkin`, `delivery.proof`, `pharmacy_visit.checkin`, `pharmacy_visit.report`), so it works offline; the screens overlay the queue on the pulled records, so there is no schema change. The check-in logic and panel are now shared by visits and deliveries (`lib/core/location/check_in.dart`, `lib/shared/widgets/check_in_panel.dart`), with the visit screens unchanged.
  - Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 152/152 passed (11 new: 5 widget tests for Today, a delivery done offline then synced, a far check-in with a reason and a refused camera, pharmacy search and visit offline then synced, Arabic/RTL; 6 unit tests for parsing, the queue overlay, suggestions and the 50 m zone); `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` built with the new plugin. Not run: integration test `integration_test/delivery_check_in_test.dart` (no device or emulator); the real camera (no device); the web preview check.
- AXILR-136 G5/G7 Visit extras: doctor requests, reminders, joint visit and the mandatory product rating, offline: merged 2026-12-04, PR #20, merge commit 3aadd1c; Plane status Blocked until verified against the real [BE] AXILR-135 and [DB] AXILR-134 (same rule as AXILR-82). Built against the mock backend (its dependencies [BE] AXILR-135 and [DB] AXILR-134 are Backlog; the additions to the visit contract in INTEGRATION.md are a proposal). In the visit report each product presented needs a 1 to 5 star rating, and a doctor visit needs at least one product (a pharmacy visit does not); Finish explains what is missing. The rep can mark a joint visit, add doctor requests (samples, literature, medical information, meeting, other, with a note) and set reminders for the doctor (tomorrow, in a week, in two weeks, with a note). Everything is saved with the visit and queued (`visit.report` fields, `reminder.create`, `reminder.done`), so it works offline. A Follow-ups card on Today shows how many reminders are due and opens the Follow-ups screen: open reminders (overdue in red, tick to mark done, offline too) and doctor requests with their status (waiting to send, open, done). No new packages, no schema change. Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 141/141 passed (7 new: rating required, joint visit with request and reminder offline then synced, Follow-ups in Arabic/RTL, and four model parsing tests; existing visit tests now rate a product); checked in the web preview: rating row, missing-product warning, request sheet, finish, request shown as Open in Follow-ups. Not run: integration test `integration_test/visit_check_in_test.dart` (updated to rate a product; no device or emulator).
- AXILR-138 G6 Plan options, three-week view, copy week and plan-changed notice: merged 2026-12-04, PR #18, merge commit 98e823a; Plane status Blocked until verified against the real [BE] AXILR-137 G6 endpoints (same rule as AXILR-109). Built against the mock backend (its dependency [BE] AXILR-137 is Backlog; the additions to the weekly plan contract in INTEGRATION.md are a proposal). Route options are shown shortest first, with the first one labelled "Shortest route". A Three weeks screen shows last week, this week and next week read-only, with each week's status and visits per day. Copy this week turns the current week's plan into next week's draft on the phone, so it works offline. When the manager changes the plan, the Plan tab shows what was added, removed or moved and the manager's note until the rep taps Got it (remembered per week in `sync_meta`, cleared on sign-out). The mock seeds approved plans for the current and previous week and has a demo button for the manager's change. No new packages, no schema change. Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 134/134 passed (8 new: options order, copy week offline, three-week view, manager change notice, Arabic/RTL, copy week and manager-edit parsing, week start).
- AXILR-82 Medical rep field app: today's visits, check-in, visit report, voice note, offline queue: merged 2026-12-04, PR #16, merge commit 0305a74; Plane status Blocked until verified against the real [BE/DB] visit service (same rule as AXILR-97 and AXILR-99). Built against the mock backend at the owner's request (the [BE/DB] visit service is not built yet; the visit contract in INTEGRATION.md is a proposal). New packages approved by the owner on 2026-12-04 and pinned in STACK.md: geolocator 14.1.2 and record 7.2.0. Today (F-02) shows the day's visits from the approved plan (pulled `visit_day`), progress, the next visit with its address and allowed hours, and lets the rep add an unplanned visit (MR-12). Check-in (MR-07) reads the location once, just in time: refused, blocked (with Open settings), switched off and no-fix cases each get a clear message. Inside the zone (company config `rules.visitCheckInRadiusM`, default 200 m, still ASSUMED) it checks in at once; farther needs a reason and is flagged; a mock location is recorded and shown. The visit report (MR-08) records products presented, the doctor's feedback, notes and voice notes (up to 2 minutes each; the microphone is asked for at the first recording). Check-in, report and voice notes are queued (`visit.checkin`, `visit.report`, `visit.voice`) with the visit's client ID, so a visit done offline is sent later; the visit in progress is kept on the phone (Drift `visit_records`, schema 4, cleared on sign-out). The mock build stands at a fixed demo spot instead of GPS. Android and iOS permission texts added (location while in use, microphone). Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 126/126 passed (12 new: distance and zone config, Today, check-in inside and outside the zone, location refused, mock location, offline-then-sync, unplanned visit, microphone refused, Arabic/RTL); `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` built with the new plugins; checked in the web preview: Today with progress and unplanned visit, visit report, microphone refused message (the browser pane blocks the microphone). Not run: integration test `integration_test/visit_check_in_test.dart` (no device or emulator).
- AXILR-109 Weekly plan builder with route options, offline draft and approval status: merged 2026-12-04, PR #15, merge commit e5e7e85; Plane status Blocked until verified against the real [BE] weekly plan endpoints (same rule as AXILR-97 and AXILR-99). Built against the mock backend at the owner's request (its BE plan endpoints are not built yet; the `plans` contract in INTEGRATION.md is a proposal). The Plan tab shows the coming working week (Sunday to Thursday) with its status (none, draft, waiting, approved, sent back with the manager's reason). The rep starts from a BE route option (`GET plans/options`, online only; offline shows a clear message) or from scratch, edits each day (day type field, training, leave or meeting; add, remove with undo, change time), sees each doctor's allowed hours, and must give a reason for every visit outside them before submitting. The draft is saved on the phone (Drift `plan_drafts`, schema 3, cleared on sign-out); submit goes through the sync queue as `plan.submit`, so a plan built offline is sent later. An approved plan is locked; a sent-back plan can be edited and submitted again. Demo buttons (mock mode only) let the manager approve or send back. Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 114/114 passed (12 new, incl. Arabic/RTL and offline-then-sync); `flutter build apk --debug --flavor demo` built; checked in the web preview: options, draft, off-hours reason, submit, approve.
- AXILR-99 i18n and theming framework: EN/AR, RTL, per-company branding: merged 2026-12-04, PR #14, merge commit 335d548; Plane status Blocked until verified against the real company config API of [BE] AXILR-48 (same rule as AXILR-97). Built against the mock backend at the owner's request; its dependency [BE] AXILR-48 company config API is still Backlog, so the `GET config` contract in INTEGRATION.md is a proposal. Company name (EN/AR), logo, brand colour per role, offered languages and module switches come from the config; it is cached on the device (`app_settings` table, Drift schema 2, kept on sign-out) and refreshed at each launch, and a failed download never blocks the app. The theme is seeded from the active role's colour. More has a language picker (phone setting, English, Arabic) that switches the whole app, including RTL. A module switched off hides its tab. The sign-in screen shows the company name. No company is hard-coded: without a config the app is unbranded. Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 102/102 passed (19 new, incl. Arabic/RTL); `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` built; checked in the web preview: Arabic name and RTL, medical blue and sales green themes.
- AXILR-97 Offline store, sync queue, retry and sync status UI: merged 2026-12-04, PR #10, merge commit 1ee0e18; Plane status Blocked (owner decision) until the app is verified against the real sync endpoints of [BE] AXILR-96. Built against the mock backend at the owner's request; its dependency [BE] AXILR-96 sync endpoints is still Backlog, so the contract in INTEGRATION.md is a proposal. Drift outbox with client UUIDs, in-order replay in batches, conflicts and rejections parked for the rep, back-off retry, pull with a stored cursor, access-token refresh on 401, sync status icon and sync centre (EN/AR), sign-out warning for unsent changes. Checks 2026-12-04: `flutter analyze` no issues; `flutter test` 83/83 passed; `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json` built. Not run: integration tests `integration_test/offline_sync_test.dart` and `app_start_test.dart` (no device or emulator).

## Waiting for review
- AXILR-208 Visit type, participants and own Core Rate (branch `feature/AXILR-208-visit-type`, mock backend). Type and names in the plan's day sheet, today's Core Rate on the current week. **Not compiled or tested: Flutter is not installed on the machine used, and the generated localization files were edited by hand.** Run `flutter gen-l10n`, `flutter analyze` and `flutter test` before merging.
None.

## Blocked
- AXILR-97 (merged) waits for the real sync endpoints of [BE] AXILR-96 to be verified.
- AXILR-99 (merged) waits for the real company config API of [BE] AXILR-48 to be verified.
- AXILR-109 (merged) waits for the real [BE] weekly plan endpoints to be verified.
- AXILR-82 (merged) waits for the real [BE/DB] visit service to be verified.
- AXILR-138 (merged) waits for the real [BE] AXILR-137 G6 endpoints to be verified.
- AXILR-136 (merged) waits for the real [BE] AXILR-135 and [DB] AXILR-134 to be verified.
- AXILR-107 (merged) waits for the real [BE] AXILR-69 delivery service and [DB] AXILR-106 to be verified.
- AXILR-133 (merged) waits for the real [BE] AXILR-132 order-on-behalf and return endpoints to be verified.
- AXILR-131 (merged) waits for the real [BE] AXILR-130 availability endpoint to be verified.
- AXILR-168 (merged) waits for a [BE] doctor service (no BE task yet; proposed contract in INTEGRATION.md).
- AXILR-171 (merged) waits for the real [BE] AXILR-135 doctor requests and BE endpoints for visit history details, joint visits and marketing requests (no BE task yet).
- AXILR-112 (merged) waits for the real [BE] deck library to be verified.
- AXILR-169 (merged) waits for a [BE] samples service (no BE task yet) to be verified.
- AXILR-170 (merged) waits for a [BE] visit history endpoint (no BE task yet) to be verified.
- AXILR-115 (merged) waits for the real [BE] targets and expenses endpoints to be verified.
- AXILR-121 (merged) waits for the real [BE] notification service to be verified.
- AXILR-179 (merged) waits for the real [BE] weekly plan endpoints to be verified (per-visit `state` proposed in INTEGRATION.md).
- Every open Mobile task waits on BE/DB work still in Backlog (checked 2026-12-03): AXILR-99 on the [BE] company config API (AXILR-48, with [DB] AXILR-101); AXILR-97 on the [BE] sync endpoints (AXILR-96, with [DB] AXILR-123); the feature tasks on their BE endpoints and on AXILR-97.

## Merged PRs
| PR | Plane ID | Branch | Merge commit |
|---|---|---|---|
| [#4](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/4) | AXILR-160 | feature/AXILR-160-flutter-scaffold | b75a683 |
| [#5](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/5) | AXILR-160 | docs/AXILR-160-progress | e448461 |
| [#6](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/6) | AXILR-44 | feature/AXILR-44-sign-in-shell | 6a96092 |
| [#7](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/7) | AXILR-44 | docs/AXILR-44-progress | 9fb6b5a |
| [#8](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/8) | AXILR-154 | feature/AXILR-154-build-flavors | 5dd7fec |
| [#9](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/9) | AXILR-154 | docs/AXILR-154-progress | a3b6010 |
| [#10](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/10) | AXILR-97 | feature/AXILR-97-offline-sync | 1ee0e18 |
| [#11](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/11) | AXILR-97 | docs/AXILR-97-progress | c7637a2 |
| [#12](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/12) | AXILR-161 | feature/AXILR-161-web-preview | 8cea248 |
| [#13](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/13) | AXILR-161 | docs/AXILR-161-progress | 6e625e6 |
| [#14](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/14) | AXILR-99 | feature/AXILR-99-theming-branding | 335d548 |
| [#15](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/15) | AXILR-109 | feature/AXILR-109-weekly-plan | e5e7e85 |
| [#16](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/16) | AXILR-82 | feature/AXILR-82-visits | 0305a74 |
| [#17](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/17) | AXILR-82 | docs/AXILR-82-progress | 5342db9 |
| [#18](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/18) | AXILR-138 | feature/AXILR-138-plan-extras | 98e823a |
| [#19](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/19) | AXILR-138 | docs/AXILR-138-progress | 6a8546b |
| [#20](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/20) | AXILR-136 | feature/AXILR-136-visit-extras | 3aadd1c |
| [#21](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/21) | AXILR-136 | docs/AXILR-136-progress | 53800a5 |
| [#22](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/22) | AXILR-107 | feature/AXILR-107-deliveries | 48e27de |
| [#23](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/23) | AXILR-107 | docs/AXILR-107-progress | ac2fa0e |
| [#24](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/24) | AXILR-133 | feature/AXILR-133-order-returns | abf32f1 |
| [#25](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/25) | AXILR-133 | docs/AXILR-133-progress | d8b2b0d |
| [#26](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/26) | AXILR-131 | feature/AXILR-131-visit-availability | 47ed6a5 |
| [#27](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/27) | AXILR-131 | docs/AXILR-131-progress | 9039add |
| [#28](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/28) | AXILR-167 | feature/AXILR-167-design-kit | 5e8d6d7 |
| [#29](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/29) | AXILR-167 | docs/AXILR-167-progress | b697ff8 |
| [#30](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/30) | AXILR-168 | feature/AXILR-168-my-doctors | 2767e1d |
| [#31](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/31) | AXILR-171 | feature/AXILR-171-doctor-request-past-visit | 219bd3b |
| [#32](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/32) | AXILR-171 | docs/AXILR-171-progress | f658fa9 |
| [#33](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/33) | AXILR-112 | feature/AXILR-112-deck-player | 784f33d |
| [#34](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/34) | AXILR-169 | feature/AXILR-169-samples | db711a3 |
| [#35](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/35) | AXILR-170 | feature/AXILR-170-history-pharmacy | 097b5ff |
| [#36](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/36) | AXILR-115 | feature/AXILR-115-targets-expenses | 2b1e49f |
| [#37](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/37) | AXILR-121 | feature/AXILR-121-notifications | 1e05c96 |
| [#38](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/38) | AXILR-121 | docs/AXILR-121-progress | 756691f |
| [#39](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/39) | AXILR-179 | feature/AXILR-179-plan-week-tabs | 82cd326 |
| [#40](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/40) | AXILR-179 | docs/AXILR-179-progress | 62b408c |
| [#41](https://github.com/mohamedelshorbagi/axil-rep-Mobile/pull/41) | AXILR-180 | feature/AXILR-180-demo-apk | 7c2ffba |

## Known issues
- Stack decisions D1-D7 approved on 2026-12-02; exact versions pinned by AXILR-160 (companion packages listed in STACK.md still need the owner's confirmation). Location package: geolocator 14.1.2, approved 2026-12-04 (AXILR-82).
- BRD/SRS not yet reconciled with the Plane backlog.
- Assumed items to confirm: medical rep GPS zone 200 m; offline conflict rule.
- GitHub CI is deferred by the owner; no automatic checks run yet.
- Offline store (AXILR-97) is plain SQLite in the app sandbox, not encrypted; encryption would need an approved package (decision needed before real visit data is stored).
- Sync centre shows the raw operation kind (e.g. `visit.create`) and payload fields; each feature task adds translated names.
- Company logo (AXILR-99) is loaded from its HTTPS address and not cached offline; offline, only the company name shows.
- Deck player (AXILR-112):
  - WhatsApp share of a deck is not in the app: it needs an approved share or URL launcher package (none is in STACK.md). Decision needed.
  - Slides are text only (title and subtitle). Images, video or PDF slides need the [BE] deck library's files and a file cache, which also needs a decision on storage.
- Visits (AXILR-82):
  - Samples, the signature and the bag came with AXILR-169; the e-detailing deck with AXILR-112. Requests, reminders, joint visit and rating came with AXILR-136.
- Samples (AXILR-169):
  - The signature is sent as strokes (points scaled to the pad), not as an image; the BE draws it. If the BE wants an image, this changes.
  - Scanning a pack's barcode (the prototype's scan button) is not in the app: it needs an approved camera scanning package.
  - The bag header says "This month's allocation"; the BE does not send the allocation period or the next allocation date yet.
- Targets and expenses (AXILR-115):
  - The receipt photo travels as base64 in the sync queue, like the delivery photo; the BE may want an upload endpoint.
  - A sent back expense cannot be corrected and resent; the rep makes a new one. Linking an expense to a visit (prototype field) is not in the app.
  - Marketing activities (MR-18/19 in the ticket source) are not in this task: the request form came with AXILR-171; recording the actual cost and the Marketing list have no ticket.
  - The demo reason for a sent back expense is English only; the BE should send it in the rep's language.
- Notifications (AXILR-121):
  - Real push was not tried on a device: it needs a company flavor with a Firebase project and a device. The demo flavor has no Firebase, so it shows the inbox only.
  - Notification text comes from the BE in both languages; the app does not build its own texts from events.
  - A visit reminder (AXILR-136) is not a phone notification yet: scheduling local reminders needs a package that `docs/STACK.md` does not list.
  - An order link opens the Deliveries tab, not a single order: the app has no order details screen.
  - The push id is not removed from the BE at sign-out; the BE should drop it when the session ends.
- Visit history and linked pharmacy (AXILR-170):
  - Missed visits with their reason (shown in the prototype's history) are not listed: the BE sends no missed-visit records yet.
  - The history lists doctor visits only; visits to linked pharmacies are sent but not listed.
  - The medical rep's pharmacy visit has no shelf photo (the sales rep's has one, AXILR-131); the counts are kept only while the visit is open, like the rest of the visit form.
- Visit extras (AXILR-136): reminders are not phone notifications yet (push is AXILR-121); they show in Follow-ups and as a count on Today. Who joined a joint visit (the manager) is not recorded, only that it was joint; the BRD may want the name. A reminder or request cannot be edited after the visit is finished.
  - Voice notes cannot be played back on the phone (no approved audio player); they are sent as base64 inside the sync queue, which the BE may want to replace with an upload endpoint.
  - The voice note recorder and real GPS were not run on a device here (no device or emulator); widget tests use fakes and the mock build uses a fixed demo spot. The new integration test `integration_test/visit_check_in_test.dart` was not run.
- Deliveries (AXILR-107):
  - The proof photo is held in memory until Confirm delivery; leaving the screen before that loses it. It then travels as base64 in the sync queue (the BE may want an upload endpoint instead).
  - The pharmacy visit's checks and note are saved only when the rep taps Save; the check-in is queued at once.
  - The 50 m zone is also used for the sales rep's pharmacy visit (ASSUMED; the BRD may set another).
  - Not in this task: ordering on behalf of a pharmacy and returns (came with AXILR-133), availability and shelf photo (AXILR-131), the sales target (came with AXILR-115).
- Orders on behalf and returns (AXILR-133):
  - The order and return forms are kept only while their screen is open; leaving it drops what was entered.
  - The estimate uses only the product discount; the 2% cash discount, special discount and points are applied by the BE. The rep cannot ask for a special discount (the pharmacy asks for it, per the business rules).
  - An order cannot be edited or cancelled from the field app, and a return cannot be withdrawn.
  - The return photo travels as base64 in the sync queue, like the delivery photo.
- Pharmacy visit availability (AXILR-131):
  - The shelf photo and counts are held only while the visit form is open; leaving before Save drops them, like the checks and note.
  - The shelf photo travels as base64 in the sync queue, like the delivery photo. Only one photo per visit.
  - Every product is listed; the BRD may want only the products the pharmacy carries or a company list.
- My doctors (AXILR-168):
  - Not in this task: the Request button and the past visit details (both came with AXILR-171); the profile's Marketing list (marketing requests, MR-19, have no ticket); tapping a linked pharmacy (AXILR-170); samples in a visit (AXILR-169). Calling the doctor needs an approved package (url_launcher), so the phone is shown only.
  - Who approves a suggestion is shown as "your manager"; the prototype names the district manager.
- Doctor request and past visit details (AXILR-171):
  - The voice note on a past visit shows its length only: playing it needs the audio from the BE and an approved audio player package.
  - Recording what a marketing activity actually cost (MR-19) and the profile's Marketing list are not in the app; there is no ticket for marketing requests yet.
  - The Marketing form lists every product; the prototype narrows the list to the doctor's specialty, which needs a product-to-specialty link the BE does not send yet.
  - The manager is shown as "your manager", as in AXILR-168.
- Design kit (AXILR-167):
  - The prototype fonts (Plus Jakarta Sans, IBM Plex Sans Arabic) are not bundled: adding them needs an approved font asset or package. The platform font is used.
  - The product default palette (mint) applies only when the company config sets no colour; the owner should confirm it is acceptable as the neutral default.
  - Dark mode colours exist in the palette but the app still runs light only.
- Weekly plan (AXILR-109): the manager edits plans on the web (FE); unplanned visits (MR-12) came with AXILR-82; copy week, the three-week view and the manager-change notice came with AXILR-138. The mock backend keeps its data only while the app runs: after a restart, sign out and in again to pull the demo doctors.

## Pending tasks
| Plane ID | Task | Story | Status |
|---|---|---|---|
| AXILR-99 | i18n and theming framework: EN/AR, RTL, per-company branding | S1.3 | Blocked (merged, waits for AXILR-48) |
| AXILR-107 | Sales rep delivery flow: today, deliveries, check-in, proof, pharmacy visit form | S4.3 | Blocked (merged, waits for [BE] AXILR-69 and [DB] AXILR-106) |
| AXILR-133 | G4 Sales rep order-on-behalf and return screens | S4.3 | Blocked (merged, waits for [BE] AXILR-132) |
| AXILR-131 | G3 Pharmacy visit availability, quantity and photo capture | S4.3 | Blocked (merged, waits for [BE] AXILR-130) |
| AXILR-109 | Weekly plan builder with route options, offline draft and approval status | S6.2 | Blocked (merged, waits for the BE weekly plan endpoints) |
| AXILR-138 | G6 Plan options, three-week view, copy week and plan-changed notice | S6.2 | Blocked (merged, waits for the BE G6 endpoints) |
| AXILR-179 | [Mobile] Plan tab with last, this and next week tabs (MR-01) | S6.2 | Blocked (merged, waits for the [BE] weekly plan endpoints) |
| AXILR-82 | Medical rep: today's visits, check-in, visit report, voice note, offline queue | S7.1 | Blocked (merged, waits for the BE visit service) |
| AXILR-136 | G5/G7 Visit extras: doctor requests, reminders, joint visit, product rating | S7.1 | Blocked (merged, waits for [BE] AXILR-135 and [DB] AXILR-134) |
| AXILR-168 | [Mobile] My doctors list and doctor profile (MR-05/06) | S7.1 | Blocked (merged, waits for a [BE] doctor service; no BE task yet) |
| AXILR-171 | [Mobile] Doctor request (MR-10) and past visit details (MR-17) | S7.1 | Blocked (merged, waits for [BE] AXILR-135 and BE endpoints with no task yet) |
| AXILR-169 | [Mobile] Samples: bag balance, hand-out with signature, visit summary (MR-16/08/11) | S7.1 | Blocked (merged, waits for a [BE] samples service; no BE task yet) |
| AXILR-170 | [Mobile] Visit history and linked pharmacy (MR-14/13) | S7.1 | Blocked (merged, waits for a [BE] visit history endpoint; no BE task yet) |
| AXILR-112 | Offline deck presenter with per-slide timing and WhatsApp share | S7.2 | Blocked (merged, waits for the [BE] deck library) |
| AXILR-115 | Targets dashboard and expense submission with receipt photo | S8.2 | Blocked (merged, waits for the [BE] targets and expenses endpoints) |
| AXILR-121 | Push registration, notification inbox and badges | S10.1 | Blocked (merged, waits for the [BE] notification service) |
| AXILR-97 | Field app offline store, sync queue, retry and sync status UI | S10.2 | Blocked (merged, waits for AXILR-96) |

## Next recommended tasks
AXILR-160, AXILR-44 and AXILR-154 are merged. Android builds need JDK 21 (STACK.md) and a flavor (`--flavor demo`, FLAVORS.md). Next: Mobile tasks whose BE dependencies are Done. Until then, feature work can build screens and offline logic against the mock backend (INTEGRATION.md), but a task is Done only when it works against the merged real BE endpoint. Respect dependencies: a DB schema task precedes its BE task, which precedes its client tasks.
