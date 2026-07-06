# Handoff — Production Dummy Data Removal

Date: 2026-07-02

## Scope

Removed production dummy data/factories/fallback behavior from provider app features and added a contract test to keep it out of `lib/`.

## Completed

- Added `test/production/no_dummy_data_contract_test.dart` to block dummy paths, factories, and fallback tokens under `lib/`.
- Removed production dummy model files/directories and dummy factories/fallbacks from Home, Items, Offers, Orders, History, Payouts, Ratings, Chat, Profile, Business Info, Settings, and Support flows.
- Replaced controller initial dummy state with empty models/lists/null details as appropriate.
- Replaced service failure dummy fallbacks with empty, null, partial-success, retry, or error behavior.
- Renamed app-owned static hub/help data away from dummy naming.
- Moved sample screen data used by tests into `test/fixtures/provider_sample_data.dart`.
- Fixed DI-owned `GetBuilder` listeners to use `autoRemove: false` for Items, Ratings, Chat, and History route/listener widgets.
- Fixed API-shaped test clients/fixtures after removing production fallbacks.
- Fixed a small analytics bar overflow caused by fixed chart height and bar/label spacing.
- Updated production-readiness checklist, decisions, and registry.

## Verification

- `fvm flutter analyze` → no issues.
- `fvm flutter test test/production/no_dummy_data_contract_test.dart` → passed.
- `fvm flutter test test/features/home test/features/items test/features/offers test/features/orders test/features/history test/features/payouts test/features/ratings test/features/settings test/features/support test/production/no_dummy_data_contract_test.dart` → passed.
- `fvm flutter test` → all tests passed.
- `rg ... lib -g '*.dart'` for dummy/data/factory tokens → no matches.
- `find lib/features -path '*dummy*' -print` → no matches.

## Notes

- Test fixture data remains under `test/fixtures` only.
- Production screens should now expose real empty/loading/error states instead of silently showing sample content.
