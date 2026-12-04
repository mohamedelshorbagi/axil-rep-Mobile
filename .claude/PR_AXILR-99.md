## Plane Task
AXILR-99 — https://app.plane.so/axil-rep/browse/AXILR-99/

## Summary
Per-company branding and languages come from the company config, so no company is hard-coded. The app reads the config from the BE, keeps a copy on the device, and applies it:
- company name and logo;
- a brand colour for each role;
- the offered languages;
- module switches that hide tabs.

More gets a language picker (phone setting, English, Arabic) that switches the whole app, including right-to-left. This was built against the mock backend: [BE] AXILR-48 is still Backlog, so the `GET config` contract is a proposal (INTEGRATION.md).

## Changes
- `CompanyConfig` (`lib/core/config/company_config.dart`): parses the config. Bad colours, languages or links fall back to the neutral look instead of failing.
- `BrandingCubit`: shows the cached config at launch, then refreshes it from `GET config` and caches the new copy. Being offline or a BE error keeps the cached look. It also stores the language the rep picked.
- `SettingsStore` / `DriftSettingsStore`: a new `app_settings` Drift table (schema version 2, with a migration). Sign-out does not clear it, because it holds no personal data.
- `AppTheme.forCompany`: builds the colour scheme from the active role's colour, falling back to the company colour, then to the default.
- `FieldApp`:
  - theme follows the role;
  - locale: the rep's choice, then the device language, then the company default;
  - title is the company name.
- Sign-in screen: company name and logo header.
- `ShellTab.forRole`: a module switched off (`modules.<tab>` = false) hides its tab. Today and More always stay.
- More tab: language picker.
- Mock backend: `GET /config` returns an invented demo company.
- New EN/AR strings for the language picker.
- Docs:
  - INTEGRATION.md: the proposed config contract and the client rules.
  - PROGRESS.md: AXILR-99 entry.

## Testing
- `flutter analyze`: no issues.
- `flutter test`: 102/102 passed (19 new). The new tests cover:
  - parsing and fallbacks;
  - choosing the language;
  - caching, offline behaviour and BE errors;
  - the Drift settings store keeping its data after the sign-out wipe;
  - the mock config;
  - in the full app: the company name in EN and in AR/RTL, the colours per role, module switches, and the language switch to Arabic and back.
- `flutter build apk --debug --flavor demo --dart-define-from-file=flavors/demo/dart_defines.json`: built.
- Manual check in the web preview:
  - the tab title shows "Demo Company" (EN) and "شركة تجريبية" (AR);
  - choosing Arabic in More switches the app to RTL;
  - the medical role shows the blue theme and the sales role the green theme.
- Not run: integration tests (no device or emulator).

## Dependencies
- Proposed contract for [BE] AXILR-48 (company config API) and [DB] AXILR-101, both still Backlog.
- No new packages.
- This branch starts from `docs/AXILR-161-progress` (PR for the AXILR-161 progress record). If that PR merges first, this PR shows only its own commit.

## Known Issues
- The logo is not cached offline; offline, the name alone shows.
- The contract must be confirmed when the BE implements AXILR-48.

## Acceptance Criteria
- [x] EN/AR localisation with RTL verified (widget tests and web preview)
- [x] Theme and branding come from the per-company config; no company hard-coded (without a config the app is unbranded)
- [x] Widget tests
- [ ] Verified against the real [BE] company config API (waits for AXILR-48)

🤖 Generated with [Claude Code](https://claude.com/claude-code)
