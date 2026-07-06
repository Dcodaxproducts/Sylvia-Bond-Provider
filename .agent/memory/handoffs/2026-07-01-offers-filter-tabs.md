# Handoff: Offers Filter Tabs

Date: 2026-07-01

## Summary

- Added Inventory-style horizontal filter tabs to Offers.
- Tabs: All, Active, Pending, Scheduled, Inactive, Expired, Rejected.
- Default filter is All, so live backend `PENDING` offers remain visible.
- Controller owns selected filter state through `OfferFilter`; widget renders `ChoiceChip`s through `GetBuilder<OffersController>`.

## Files

- `lib/features/offers/data/enum/offer_filter.dart`
- `lib/features/offers/presentation/controller/offers_controller.dart`
- `lib/features/offers/presentation/widgets/list/offers_filter_tabs.dart`
- `lib/features/offers/presentation/widgets/list/offers_list_view.dart`
- `assets/languages/en.json`
- `assets/languages/ar.json`
- `test/features/offers/offers_screen_test.dart`
- `test/features/enum_metadata_architecture_test.dart`

## Verification

- `fvm flutter test test/features/offers/offers_screen_test.dart`
- `fvm flutter test test/features/offers/offers_screen_test.dart test/features/offers/offers_api_integration_test.dart test/features/offers/offers_architecture_test.dart test/features/enum_metadata_architecture_test.dart`
- `fvm flutter analyze`
- `git diff --check`
- `code-review-graph build`
