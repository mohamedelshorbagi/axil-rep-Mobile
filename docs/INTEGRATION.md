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
- Mock mode shows no corner ribbon (removed by AXILR-180 so the demo APK looks like the real app); the demo buttons (plan decisions, sync centre) still show.
- Release builds refuse `USE_MOCK_API` (`AppConfig` throws), so a store build can never ship the mock.
- Mocked today: `POST /auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/password/reset-request`, `/auth/password/set`, `GET /me`. Anything else returns 404.
- When a feature task needs an endpoint the BE has not merged yet, add a case to `MockBackend._route` that matches the BE OpenAPI contract, plus a test in `test/core/mock_backend_test.dart`. When the BE endpoint is merged, test against it with `--dart-define=API_BASE_URL=...`; the mock case can stay for demos.

## Sync contract (PROPOSED by AXILR-97, to be confirmed by axil-rep-BE AXILR-96)
The field app writes every change to its local outbox first and replays it later. Until AXILR-96 defines the real endpoints, the app and the mock backend use this contract. If the BE changes it, update `lib/core/sync/sync_api.dart` and the mock together.

`POST sync/push` (Bearer token). The BE applies the operations in the order given and answers one result per operation:

```json
{"operations": [
  {"clientId": "<uuid v4>", "kind": "visit.create", "payload": {"...": "..."},
   "createdAt": "2026-12-03T09:00:00Z", "resolution": "keepClient"}
]}
```
```json
{"results": [
  {"clientId": "<uuid>", "status": "applied"},
  {"clientId": "<uuid>", "status": "duplicate"},
  {"clientId": "<uuid>", "status": "conflict", "serverVersion": {"...": "..."}},
  {"clientId": "<uuid>", "status": "rejected", "reason": "Human-readable reason"}
]}
```

- `clientId` is generated on the device and is the idempotency key. Sending it again must answer `duplicate` and never store twice (DB: unique client IDs, axil-rep-DB AXILR-123).
- `resolution: "keepClient"` is sent only when the rep chose "Keep mine" after a conflict; the BE then applies the client version.
- `conflict` and `rejected` do not stop the batch; the app parks them for the rep and continues with the next operations.
- A non-2xx answer (or no answer) means nothing in the batch is confirmed; the app resends the same client IDs later.

`GET sync/pull?since=<cursor>` (Bearer token; no `since` on the first pull) returns server records the rep may see that changed after the cursor:

```json
{"changes": [{"entity": "doctor", "id": "<id>", "deleted": false, "data": {"...": "..."}}],
 "cursor": "<opaque>", "hasMore": false}
```

The cursor is opaque to the app and stored with the received records in one transaction.

Mock backend: `POST /sync/push` and `GET /sync/pull` follow this contract in memory (reset on relaunch). For demos, a payload with `"simulate": "conflict"` answers `conflict` (until resent with `keepClient`) and `"simulate": "reject"` answers `rejected`. The sync centre shows "Demo tools" buttons for both in mock mode.

## Company config contract (PROPOSED by AXILR-99, to be confirmed by axil-rep-BE AXILR-48)
`GET config`, no token, so the sign-in screen is branded too. It returns no secrets (SMS/push credentials stay on the BE).

```json
{
  "company": { "name": { "en": "Demo Company", "ar": "شركة تجريبية" }, "logoUrl": "https://…/logo.png" },
  "theme": {
    "primary": "#00695C",
    "secondary": "#F9A825",
    "roles": { "medical_rep": "#1565C0", "sales_rep": "#2E7D32" }
  },
  "locales": ["en", "ar"],
  "defaultLocale": "en",
  "modules": { "plan": true, "doctors": true, "samples": true, "pharmacies": true, "deliveries": true, "returns": true }
}
```

Client rules:
- Colours are `#RRGGBB`. `theme.roles.<role code>` seeds the colour scheme while that role is active; otherwise `theme.primary` is used. Without either, the neutral default theme is used.
- `locales` is limited to the languages the app ships (en, ar). The app uses the device language when it is offered, otherwise `defaultLocale`. The rep can override this in More → Language; the choice is kept on the device.
- `modules.<tab>` = false hides that tab. Today and More are always shown, and an unlisted module is on.
- `logoUrl` must be HTTPS. The logo is not cached offline yet; the name is shown if the logo cannot load.
- The answer is cached on the device (the `app_settings` table, which survives sign-out). Each launch shows the cached copy first, then refreshes it. A failed download never blocks the app.

Mock backend: `GET /config` returns `MockBackend.demoConfig`, an invented company.

## Weekly plan contract (PROPOSED by AXILR-109, to be confirmed by the axil-rep-BE weekly plan task)
The plan uses the sync contract above, so it works offline:
- **Doctors and pharmacies** arrive in `GET sync/pull` as `entity: "account"` records:
  ```json
  { "type": "doctor", "name": { "en": "…", "ar": "…" }, "specialty": { "en": "…", "ar": "…" }, "class": "A", "window": { "from": "11:00", "to": "13:00" } }
  ```
  `type` is `doctor` or `pharmacy`. `window` holds the hours in which visits are allowed.
- **Submitting** queues a `plan.submit` operation (client ID, replayed by `POST sync/push`). Its payload is the whole week:
  ```json
  { "weekStart": "2026-12-06", "days": [ { "date": "2026-12-06", "type": "field", "visits": [ { "accountId": "doc-1", "time": "11:30", "offHoursReason": "…" } ] } ] }
  ```
  - The working week is Sunday to Thursday.
  - `type` is `field`, `training`, `leave` or `meeting`; only field days carry visits.
  - A visit outside the account's `window` must carry `offHoursReason`; the app refuses to submit without one. The BE should re-check this and flag the visit to the manager.
  - Resubmitting sends a new operation with a new client ID; the latest one replaces the earlier plan for that week.
- **Status** comes back in the pull as `entity: "plan"`, `id` = `weekStart`. `data` is the plan plus `status` (`submitted`, `approved` or `rejected`) and, when rejected, `reason`.
  - An approved plan is locked in the app.
  - Changes made after a rejection, or while the plan waits for the manager, are kept as a draft until submitted again.
- **Route options:** `GET plans/options?week=YYYY-MM-DD` (Bearer token) returns `{ "options": [ { "id", "km", "hours", "note": { "en", "ar" }, "plan": { …same shape as above… } } ] }`. It needs a connection; offline, the app says so and the rep can build the plan by hand.
- **Drafts** are stored only on the phone (the `plan_drafts` table, cleared on sign-out).

Additions PROPOSED by AXILR-138 (G6, to be confirmed by [BE] AXILR-137):
- **Route options** should come ordered by road distance, shortest first. The app also sorts them by `km` and labels the first one "Shortest route".
- **Three-week view:** the pull keeps the `plan` records of the previous, current and next week. Since AXILR-179 the Plan tab shows them as Last week, This week and Next week tabs; the past two are read-only.
- **Copy week** happens on the phone: this week's plan, moved seven days, becomes next week's draft and is submitted as usual with `plan.submit`. No endpoint is needed.
- **Manager edits:** when the manager changes a plan, its `plan` record carries `managerEdit`:
  - `{ "at": UTC ISO 8601, "note": optional text, "changes": [ { "date": "YYYY-MM-DD", "accountId", "change": "added" | "removed" | "moved", "from": "HH:mm", "to": "HH:mm" } ] }`;
  - `from` is set for removed and moved visits, `to` for added and moved ones;
  - `at` identifies the edit: the app shows a notice until the rep taps "Got it", and remembers that per week in `sync_meta` (cleared on sign-out);
  - the push notification for the edit belongs to the notification task (AXILR-121).

Additions PROPOSED by AXILR-179 (Plan tab week tabs, to be confirmed by the [BE] weekly plan endpoints):
- **Visit outcome:** in the pulled `plan` records of the current and past weeks, each visit may carry `"state": "done" | "missed"` and, for a missed one, `"missedReason"`. A visit without `state` is still planned. The Plan tab counts done and missed visits per week and per day from it and marks the next visit of today.
- **Distance:** the app shows straight-line kilometres between consecutive stops that have a location. If the BE has the road distance per day or week, it can send it in the `plan` record later; nothing depends on it yet.

Mock backend:
- The first pull returns nine invented accounts (`MockBackend.demoAccounts`).
- `plan.submit` is stored as the week's `plan` record.
- `GET /plans/options` returns two routes. Tuesday has one visit outside its doctor's hours, so the flag shows.
- `POST /demo/plans/decide` (demo only, behind the plan screen's "Demo" buttons) approves the plan or sends it back.
- The first pull also brings approved plans for the current and the previous week (AXILR-138). Their visits before now are `done`, except the last visit of the second day, which is `missed` with a reason (AXILR-179).
- `POST /demo/plans/edit` (demo only) plays the manager: it removes one visit, moves one by an hour, adds Dr. Dalia Fathy, approves the plan and fills `managerEdit`.
- The mock forgets everything when the app restarts, while the phone keeps its pull cursor. After a restart, sign out and in again to see the demo doctors.

## Visit contract (PROPOSED by AXILR-82, to be confirmed by the axil-rep-BE visit service task)
The medical rep's day works offline: reference data comes through the sync pull, and everything the rep records goes through the sync queue with client-generated IDs.

- **Pulled records:**
  - `visit_day`, id `YYYY-MM-DD`: `{ "date", "visits": [ { "id", "accountId", "time": "HH:mm" } ] }`. The BE builds it from the approved weekly plan, including the manager's changes.
  - `product`, id = product code: `{ "name": { "en", "ar" } }`.
  - `account` (from the weekly plan contract) gains optional `lat`, `lng` (WGS84 degrees) and `address: { "en", "ar" }`. Without a pin the check-in is recorded with no distance.
- **Company config:** `rules.visitCheckInRadiusM` (integer metres, default 200, ASSUMED until the BRD confirms it).
- **Queued operations** (all carry the visit's client ID `id`; replaying one is harmless):
  - `visit.checkin`: `{ "id", "accountId", "scheduledId" (null for an unplanned visit), "at" (UTC ISO 8601), "lat", "lng", "accuracyM", "distanceM", "mocked", "farReason" }`. `distanceM` and `mocked` are what the phone measured; the BE recomputes the distance, validates, and flags far or mock-location check-ins for the supervisor. `farReason` is required by the app when the rep is outside the zone.
  - `visit.report`: `{ "id", "finishedAt", "products": [code], "feedback": "positive" | "neutral" | "concerned" | null, "notes", "voiceNotes": [noteId] }`.
  - `visit.voice`: `{ "id" (note ID), "visitId", "seconds", "mime" ("audio/mp4", AAC 32 kbit/s mono), "audio" (base64) }`. One operation per note, at most 2 minutes (about 480 KB). Transcription is V2. If the BE prefers a separate upload endpoint for audio, this operation changes; the rest stays.
- **Mock backend:** sends a demo `visit_day` for the current date (weekends included), six products, and map pins around a fixed demo spot that the mock build uses as the phone's position. Visit operations are applied and echoed as `visit` / `visit_voice` records without the audio.

Additions PROPOSED by AXILR-136 (G5/G7, to be confirmed by [BE] AXILR-135 and [DB] AXILR-134):
- `visit.report` gains `"accountId"`, `"ratings": { code: 1..5 }` (one per product presented; required by the app for a doctor visit, which needs at least one product), `"jointVisit": bool` and `"requests": [ { "id" (client ID), "type": "samples" | "literature" | "medicalInfo" | "meeting" | "other", "note" } ]`. The BE creates one open doctor request per entry, keyed by its client ID.
- New queued operations:
  - `reminder.create`: `{ "id" (client ID), "accountId", "due": "YYYY-MM-DD", "note", "visitId" }`. Sent after the report of the visit it was set in.
  - `reminder.done`: `{ "id", "at" (UTC ISO 8601) }`. Replaying it is harmless.
- New pulled records:
  - `reminder`, id = client ID: `{ "id", "accountId", "due", "note", "visitId", "done" }`. Done reminders may be sent once with `done: true` or deleted.
  - `doctor_request`, id = client ID: `{ "id", "accountId", "visitId", "type", "note", "status": "open" | "done" }`. The office changes the status; the app shows it in Follow-ups.
- **Mock backend:** turns the report's requests into open `doctor_request` records, stores reminders and marks them done, and seeds one reminder due today and one handled request.

## Sales rep delivery contract (PROPOSED by AXILR-107, to be confirmed by [BE] AXILR-69 and [DB] AXILR-106)
The sales rep's day works offline the same way as the medical rep's: reference data comes through the sync pull, and everything the rep records goes through the sync queue.

- **Pulled records:**
  - `pharmacy`, id = pharmacy ID: `{ "name": { "en", "ar" }, "area": { "en", "ar" }, "address": { "en", "ar" }, "lat", "lng", "contact", "phone", "bestTime": { "en", "ar" }, "stock": [ { "productId", "qty", "updated": "YYYY-MM-DD" } ], "lastVisit": "YYYY-MM-DD" }`. Only `name` is required. A pharmacy without `lat`/`lng` is checked in with no distance.
  - `delivery`, id = order number: `{ "pharmacyId", "day": "YYYY-MM-DD", "status": "preparing" | "ontheway" | "delivered", "lines": [ { "productId", "qty" } ], "total" (EGP, server-calculated), "pay": "cash" | "credit", "checkIn": { …as below… }, "deliveredAt", "hasPhoto" }`. The app shows the deliveries whose `day` is today.
  - `pharmacy_visit`, id = client ID: `{ "id", "pharmacyId", "day", "checkIn": { … }, "checks": { "displayed", "stockChecked", "offerExplained": bool }, "note", "finishedAt" }`.
  - `product` (from the visit contract) gives product names.
- **Company config:** `rules.deliveryCheckInRadiusM` (integer metres, default 50). The same zone is used for a sales rep's pharmacy visit (ASSUMED).
- **Queued operations** (keyed by the order number or the visit's client ID; replaying one is harmless):
  - `delivery.start`: `{ "id", "at" }`. The order goes from preparing to on the way.
  - `delivery.checkin`: `{ "id", "pharmacyId", "at", "lat", "lng", "accuracyM", "distanceM", "mocked", "farReason" }`. Same rules as `visit.checkin`: the BE recomputes the distance and flags far or mock-location check-ins to the supervisor; the app requires `farReason` outside the zone.
  - `delivery.proof`: `{ "id", "deliveredAt", "photo" (base64 JPEG, at most 1280 px, quality 70), "mime": "image/jpeg" }`. Marks the order delivered. There is no cash collected step (decision 2026-12-03). If the BE prefers a separate upload endpoint for photos, this operation changes; the rest stays.
  - `pharmacy_visit.checkin`: `{ "id", "pharmacyId", "day", "checkIn": { "at", "lat", "lng", "accuracyM", "distanceM", "mocked", "farReason" } }`.
  - `pharmacy_visit.report`: `{ "id", "pharmacyId", "day", "finishedAt", "checks": { "displayed", "stockChecked", "offerExplained" }, "note" }`.
- **Mock backend:** the first pull brings four invented pharmacies around the demo spot (El-Shifa inside the 50 m zone, Al-Nour about 150 m away) and three deliveries for today (on the way, preparing, delivered). Sales operations update those records; the photo is dropped and only `hasPhoto: true` is kept.

## Order on behalf and return contract (PROPOSED by AXILR-133, to be confirmed by [BE] AXILR-132)
The sales rep can order for a pharmacy and raise an expired-stock return for it, offline, through the sync queue. The BE records that the rep acted on behalf of the pharmacy (the rep comes from the token) in its audit log.

- **`product`** (from the visit contract) gains `"price"` (list price per pack in EGP) and `"discountPct"` (the product discount, 0 to 100). A product without a price is not offered for ordering. The app shows only an estimate (list price less the product discount, labelled "before cash discount"); it never sends a price or a total.
- **Queued operations** (keyed by a client ID the app generates; replaying one is harmless):
  - `order.create`: `{ "id", "pharmacyId", "onBehalf": true, "createdAt" (UTC ISO 8601), "lines": [ { "productId", "qty" } ], "pay": "cash" | "credit" }`. The BE prices it (product discount, 2% cash discount, special discount, points), reserves stock and sends it to tele sales like any pharmacy order (state `requested`, or `preorder` when out of stock).
  - `return.create`: `{ "id", "pharmacyId", "onBehalf": true, "createdAt", "productId", "qty" (1..9999), "expiry": "YYYY-MM", "batch", "photo" (optional, base64 JPEG), "mime" }`. It goes to the manager for approval. If the BE prefers a separate upload endpoint for photos, this operation changes; the rest stays.
- **Pulled records:**
  - `order`, id = the client ID: the payload above plus `"number"` (order number), `"status"` (an order state name) and `"total"` (EGP, the BE's figure).
  - `return`, id = the client ID: the payload above without the photo, plus `"number"` (e.g. `R-204`), `"status": "pending" | "approved" | "rejected"`, `"reason": { "en", "ar" }` when rejected and `"hasPhoto"`. An approved return is replaced on the next delivery.
- **Mock backend:** products have invented prices and discounts; `order.create` is priced (product discount, then 2% for cash), numbered from 10490 and set to `requested`; `return.create` is numbered and set to `pending` (the photo is dropped). The first pull brings two earlier returns, one approved and one rejected with a reason.
## Pharmacy visit availability contract (PROPOSED by AXILR-131, to be confirmed by [BE] AXILR-130)
The sales rep's pharmacy visit form also records how many packs of each product are on the shelf and an optional shelf photo. It extends the sales rep delivery contract above; nothing else changes.

- **`pharmacy_visit.report`** gains `"availability": [ { "productId", "qty" } ]`: one line per product the rep counted, `qty` 0 to 9999, where 0 means not on the shelf. A product left out was not counted (the list may be empty). It may also carry `"photo"` (base64 JPEG) and `"mime"`. If the BE prefers a separate upload endpoint for photos, this changes; the rest stays.
- **Pulled `pharmacy_visit`** records carry `availability` as sent, and `"hasPhoto": true` instead of the photo.
- **Pulled `pharmacy`** records: the BE sets each counted product's stock line to `{ "productId", "qty", "updated": the visit day }` and `"lastVisit"` to the visit day. Until that arrives, the app applies the counts of a finished visit to the pharmacy's stock itself, unless the pulled line is newer.
- **Mock backend:** does the same; the photo is dropped and `hasPhoto` set.

## My doctors contract (PROPOSED by AXILR-168, to be confirmed by a [BE] doctor service task; none exists yet)
My doctors (MR-05) and the doctor profile (MR-06) read only pulled records, so they work offline. Suggestions to the manager go through the sync queue.

- **Pulled `account`** records of type `doctor` gain optional profile facts. An older record without them still lists the doctor.
  - `"title"`: one of `prof`, `aprof`, `lect`, `cons`, `spec`, `res`, `gp`.
  - `"universityStaff"` and `"prescriber"`: booleans.
  - `"patientsPerDay"`: `a` (under 10), `b` (10–20), `c` (20–40) or `d` (over 40).
  - `"patientClasses"`: a list of `A`, `B`, `C`.
  - `"area"` and `"governorate"`: `{ "en", "ar" }`.
  - `"phone"`: a string.
  - `"pharmacies"`: the `account` ids of the linked pharmacies (type `pharmacy`).
- **Pulled `visit_history`** records: `{ "id", "accountId", "date": "YYYY-MM-DD", "products": [productId], "samples": n, "feedback": "positive" | "neutral" | "concerned" }`, the doctor's past visits. The profile shows the latest five, merged with the visits finished on the phone (the phone's copy wins; one still queued shows "Waiting to send").
- **`doctor.change`**: `{ "id" (client ID), "accountId", "changes": { only the fields that changed, named as in the account record } }`. The manager approves it before the profile changes.
- **`doctor.suggest`**: `{ "id", "name", "specialty", "place", "phone"? }`, a doctor who is not in the rep's list.
- **Pulled `doctor_change` and `doctor_suggestion`** records echo the payload with `"status": "pending" | "approved" | "rejected"`. The app shows the pending ones (and the ones still queued) as waiting for the manager. An approved change arrives as an updated `account` record.
- **Start visit** from the profile opens the doctor's visit planned for today if there is one; otherwise it opens an unplanned visit (visit contract above).
- **Mock backend:** adds the facts to the demo doctors, a second linked pharmacy (`ph-nile`) and five past visits, and returns each suggestion as `pending`.

### Samples (PROPOSED by AXILR-169, to be confirmed by a [BE] samples task; none exists yet)
- **Pulled `sample_bag`** records, keyed by product ID: `{ "allocated", "given", "batch"?, "expiry"? }`. `allocated` is the rep's units for the period, `given` what the office has counted from visits it received. A record with no allocation is ignored.
- **Pulled `sample_handout`** records, keyed by the visit ID: `{ "accountId", "at" (ISO time), "items": [ { "productId", "qty" } ], "signed": bool }`.
- The app shows left = allocated − given − the samples of visits finished on the phone that have no `sample_handout` yet. So the BE must count a visit's samples in `given` and send its handout in the same pull.
- **`visit.report`** gains:
  - `"samples": [ { "productId", "qty" } ]`, empty when none;
  - `"signature": { "at", "strokes": [ [x1, y1, x2, y2, ...] ] }` or null. Points are 0..1 of the pad's width and height, rounded to 3 decimals. It is required by the app when any sample is given.
  - The BE should reject samples above what is left, and samples without a signature.
- **`samples.request`**: `{ "id" (client ID), "productId", "qty" (1-9999), "note" }`. The pulled **`sample_request`** echoes it with `"status": "pending" | "approved" | "rejected"`. An approved request raises `allocated` in `sample_bag`.
- **Mock backend:** a bag of four products (Lipovan running low) and handouts for four of the demo past visits. A report's samples raise `given` and add a handout; a request comes back `pending`.

### Deck library (PROPOSED by AXILR-112, to be confirmed by the [BE] deck library task)
- **Pulled `deck`** records: `{ "productId", "name": { "en", "ar" }, "slides": [ { "title": { "en", "ar" }, "subtitle": { "en", "ar" }? } ] }`, keyed by the deck ID. The app keeps them in the local store and lists them in the visit, so they present offline. A deck with no product or no slides is ignored. A deleted record removes the deck from the phone.
- **`visit.report`** gains `"slideSeconds": { productId: [seconds per slide, in deck order] }` for each product presented with its deck (a product picked without the deck has no entry). The BE stores it with the visit and sends it back in `visit_history` as `presented[].slideSeconds` (AXILR-171).
- Text slides only for now. Image, video or PDF slides need a file URL per slide and a download-and-cache step at sync; to be agreed with the BE deck library.
- **Mock backend:** three demo decks (Cardiora 6 slides, Lipovan 3, Glucanet XR 4).

### Doctor request and past visit details (PROPOSED by AXILR-171, same status as above)
- **Pulled `visit_history`** records gain optional details for the past visit screen (MR-17). A record without them still opens.
  - `"time": "HH:mm"` (check-in), `"distanceM"` and `"minutes"` (time in the clinic): numbers.
  - `"presented": [{ "product", "stars": 1-5, "slideSeconds": [n, ...] }]`, in the order presented.
  - `"samplesGiven": [{ "product", "qty", "signed": bool }]`. When present it replaces `"samples"` as the count.
  - `"note"`, `"request"` (what the doctor asked for) and `"voiceSeconds"`.
- **`doctor.request`**: `{ "id" (client ID), "accountId", "type": "other", "note" }`, a request made outside a visit. It becomes an open `doctor_request` record, the same as one sent with a visit report (AXILR-136).
- **`doctor.jointVisit`**: `{ "id", "accountId", "note", "date": "YYYY-MM-DD", "time": "HH:mm" }`, a joint visit asked of the manager.
- **`marketing.request`**: `{ "id", "accountId", "type": "conf" | "lecture" | "gift" | "clinic" | "other", "products": [productId], "estimate": EGP (integer), "date": "YYYY-MM-DD", "purpose" }`, a marketing activity for the manager to approve.
- **Pulled `joint_visit_request` and `marketing_request`** records echo the payload with `"status": "pending" | "approved" | "rejected"` (and later `"done"` for marketing). The profile shows the pending ones, and the ones still queued, as waiting for the manager.
- **Mock backend:** details on four of the five past visits (hist-5 stays an older record); `doctor.request` becomes an open `doctor_request`; the other two come back `pending`.

### Visit history and linked pharmacy (PROPOSED by AXILR-170, same status as above)
- **History** reads the pulled `visit_history` records (AXILR-168/171) and the visits finished on the phone; no new record type.
- **`visit.report`** for a visit to a pharmacy linked to a doctor (`accountId` is the pharmacy) gains `"availability": [ { "productId", "qty" } ]`, `qty` 0 to 9999 where 0 means not on the shelf; a product left out was not counted. In such a report `products`, `ratings` and `samples` are empty; `notes` holds the pharmacist's feedback.
- **Missed visits** (MR-14) would need the BE to send missed plan visits with their reason; not proposed yet.

## Targets and expenses contract (PROPOSED by AXILR-115, to be confirmed by the [BE] targets and expenses task)
- **Pulled `target`** records: `{ "role": "medical_rep" | "sales_rep", "name": { "en", "ar" }, "actual": number, "goal": number > 0, "unit": "count" | "egp", "period": "YYYY-MM", "order": int }`, keyed by target ID. The app shows the active role's targets of the latest period, in `order`. The BE computes `actual` (for linked pharmacy sales each pharmacy counts once). A record without a name, goal or valid period is ignored.
- **`expense.create`**: `{ "id" (client ID), "type": "fuel" | "transport" | "parking" | "hospitality" | "conference" | "other", "amount": EGP (up to 2 decimals, 0.01-100000), "date": "YYYY-MM-DD", "note", "receipt" (base64 JPEG), "mime", "createdAt" }`. Applying it twice with the same ID must not create two expenses.
- **Pulled `expense`** records echo the payload without the receipt, with `"status": "pending" | "approved" | "rejected"` and `"reason"` when rejected (in the rep's language).
- **Mock backend:** five targets (four medical, one sales) for the current month, four earlier expenses (one pending, two approved, one rejected); `expense.create` comes back `pending`.

## Notification contract (PROPOSED by AXILR-121, to be confirmed by the [BE] notification service task)
- **`device.register`**: `{ "id" (client ID), "pushId": the Firebase push id (FID) of this app on this phone, "platform": "android" | "ios", "at" }`, sent after sign-in and whenever the push id changes. The BE keeps one row per push id for the signed-in user (the same id again is not a new row) and sends push through the company's own Firebase project. It should drop the row when the session ends.
- **Pulled `notification`** records, keyed by notification ID: `{ "role": "medical_rep" | "sales_rep" (absent for both), "title": { "en", "ar" }, "body": { "en", "ar" }, "at": ISO time, "tone": "neutral" | "good" | "warn" | "bad" | "info", "read": bool, "link": { "type": "visit" | "plan" | "deliveries" | "returns" | "expenses" | "targets", "id", "doctorId" } }`. A `visit` link needs `id` (the past visit) and `doctorId`; an unknown link opens nothing. A record without a title or time is ignored.
- **`notification.read`**: `{ "id" (client ID), "ids": [notification IDs], "at" }`. The BE marks them read; the next pull returns them with `"read": true`. Applying it twice is harmless.
- **Push message**: any data; the app only uses it as a signal to sync (and to open the inbox when tapped). The inbox content always comes from the pull, so nothing personal needs to be in the push payload.
- **Mock backend:** four medical rep notifications (visit comment, plan approved, expense sent back, joint visit, one already read) and three sales rep ones (orders ready, return approved, return rejected, one already read); `notification.read` comes back read; `device.register` is accepted.
