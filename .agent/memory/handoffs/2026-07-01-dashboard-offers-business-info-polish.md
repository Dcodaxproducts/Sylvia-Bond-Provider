# Handoff: Dashboard Offers Business Info Polish

## Scope

- Reduced Home spacing between metric grid and performance chart.
- Added shared dashboard notification/header chrome for Home, Items, Orders, Offers, and Settings tabs.
- Changed Offers create UX:
  - show FAB only when visible offers exist;
  - show empty state with Create Offer action when the list is empty.
- Added Business Info re-approval warning before PATCH.
- After successful Business Info update, clear local auth session and route to Login.
- Re-seeded QA provider data through real APIs and documented ids in `docs/api/provider_test_account.md`.

## Live Seed Data

- Inventory:
  - `cmr1uyt8e0019j54bfpvo1mus` — `QA API Gift Hamper 20260701091330`
  - `cmr1uyvhn001bj54b0zj96sub` — `QA API Floral Bundle 20260701091330`
- Offers:
  - `cmr1uyxo8001dj54bzpzezcwn` — `QA Hamper Launch 20260701091330`
  - `cmr1uyzth001fj54bydvwtd1w` — `QA Floral Boost 20260701091330`

## Verification

- `fvm dart format --page-width 110 ...` — formatted 20 files, 0 changed.
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart test/features/items/items_screen_test.dart` — passed, 13/13.
- `fvm flutter test test/features/offers/offers_screen_test.dart test/features/business_info/business_info_screen_test.dart` — passed, 11/11.
- `fvm flutter test test/features/settings/settings_screen_test.dart test/features/orders/orders_screen_test.dart` — passed, 18/18.
- `fvm flutter analyze` — no issues found.
- `git diff --check` — clean.
- `code-review-graph update --brief` — completed; warned that `HEAD~1` is unavailable, then analyzed changed files with risk score 0.00.

## Notes

- Earlier parallel Flutter commands created `flutter_01.log`, `flutter_02.log`, and `flutter_03.log`; they are generated crash logs and were not required for this patch.
- `.fvmrc` is still pinned to Flutter `3.41.9`; verification used that SDK.
- Business Info intentionally logs the user out after a successful update because backend may move the provider back to pending approval.
