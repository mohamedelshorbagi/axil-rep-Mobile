# Architecture — axil-rep-Mobile

Status: baseline architecture from the approved decisions; the folder layout below was created by the scaffold task AXILR-160.

## Style and responsibilities
Offline-first. Every user action that changes data is written to a local store and a sync queue first, then replayed to the BE in order with client-generated IDs so repeated uploads never duplicate. A sync centre shows pending items. Conflict rule (assumed, to confirm): keep the rep's visit and show both versions for review. GPS check-in distance is recorded on the device but the BE is the authority that validates and flags (far check-in, mock location). Branding, locales and module flags come from the BE config at launch; no company is hard-coded and each company ships its own store app build.

## Folder structure
```text
(created by the scaffold task AXILR-160; lib/core/i18n/generated holds gen-l10n output)
lib/core        auth/session, config, i18n, theme, networking, sync engine
lib/features/   auth, plan, visits, doctors, samples, decks, deliveries, targets, expenses, notifications
lib/shared      widgets and utilities (the field design kit: cards, hero, chips, banners, rows, tab bar; colours only from FieldPalette)
assets/i18n     en, ar
test/           unit and widget tests
integration_test/
flavors/        per-company build settings; only flavors/demo is committed (FLAVORS.md, AXILR-154)
```

## Component boundaries and integration points
Talks only to axil-rep-BE over REST. Never calls the database. Depends on BE endpoints for auth, config, plan, visit, delivery, deck, targets, expenses, notifications and sync. The pharmacy app is a separate repository; do not share code by copying: if shared code is needed, propose a Plane task.

## Data flow
Client action, then BE API (authorisation, validation, business rules), then PostgreSQL. Notifications flow from BE events to push/SMS providers and back into in-app inboxes. Offline clients queue changes and replay them with client-generated IDs.

Field app sync (AXILR-97, `lib/core/sync`): every change is written to the Drift outbox (`sync_operations`) with a client UUID, then `SyncEngine` replays it in order in batches of 20 and pulls server changes into `synced_records` (contract in INTEGRATION.md). `SyncCubit` runs after each change, on app resume, every 30 s when something is due (back-off 15 s up to 15 min after failures) and on "Sync now". A conflict or rejection is parked for the rep in the sync centre (both versions shown; "Keep mine" resends with `keepClient`, "Use server version" drops the local change). An explicit sign-out wipes the store; an ended session keeps unsynced work for the same rep, and a different rep signing in starts with an empty store. A 401 refreshes the access token once (`AuthCubit.accessToken`).

## Business rules that shape this repo
- Price order: product discount, then 2% cash discount, then special discount, then points. The server recalculates every price; client totals are never trusted.
- Special discount: the pharmacy only asks (optional note, no percentage). The sales manager approves with a percentage or EGP value (no cap) or rejects with a reason. The order waits in `awaiting` until decided. Threshold default EGP 5,000 (configurable).
- Points: 1 point per EGP 10 of delivered orders and approved supplier invoices; 1 point = EGP 0.10; points expire after 12 months. All rates come from per-company configuration.
- Order states: preorder, requested, awaiting, accepted, preparing, ontheway, delivered, cancelled, rejected. A pharmacy may cancel only in requested, awaiting or preorder.
- Stock: reserved when the order is placed, deducted when it goes out for delivery, picked first-expiry-first by batch. Available = on hand minus reserved. At 0 available a product becomes Pre-order; pre-orders auto-release when stock is received.
- GPS: sales rep delivery check-in zone 50 m (farther allowed with a reason and flagged to the supervisor). Medical rep visit zone 200 m is ASSUMED and must be confirmed against the BRD; keep it configurable.
- Marketing ROI = (increase - cost) / cost against the preceding equal period. A pharmacy linked to several doctors counts once in team and rep totals.
- White-label: one product deployed separately per company, each with its own database, branding, SMS/push credentials and store apps. No company name, logo, colour or credential may be hard-coded.
- Languages: English and Arabic with full RTL in every client.
- V2 (out of scope for V1): voice-note transcription and automated WhatsApp notifications. A user-initiated WhatsApp share of a deck from the field app is in scope.
- Source of truth: BRD, Requirements Specification V1 and SRS are authoritative (not yet reconciled with the Plane backlog). The MedicalTech V1 prototype (Claude artifact de6b7f0d-1f08-4d0b-affd-6c9694f1eef5) is the UX and rule reference and is READ-ONLY: never edit it or old chats.

## Architectural decisions recorded so far
1. Five separate repositories, one Plane project; the two mobile apps stay separate (field app vs pharmacy app).
2. One product deployed separately per company with its own database and store apps (white-label); everything company-specific is configuration.
3. The pharmacy is available on mobile and web; Angular serves all management personas, driven by roles and permissions.
4. The BE recalculates all prices; the DB enforces integrity; clients never own business totals.
5. Decided 2026-12-02 (details in STACK.md D1-D7): SQL-first schema owned by axil-rep-DB with Flyway; ASP.NET Core Identity + JWT with refresh tokens; EF Core for mapping only; Bloc + Drift + FCM on Flutter; PrimeNG on Angular; Google Maps with a per-company key; customer-owned hosting with container images; SMS behind a provider interface.
6. Still undecided: first SMS provider, background job library, CI details, exact package versions (pinned by the scaffold task) and GitHub CI (deferred). Do not decide these inside a feature task.
