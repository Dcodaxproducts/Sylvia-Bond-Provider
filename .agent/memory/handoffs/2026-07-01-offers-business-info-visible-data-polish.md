# Handoff: Offers Visible Data + Business Info Polish

Date: 2026-07-01 11:22 PKT

## Summary

- Fixed Offers list not showing live seeded offers. Root cause: backend-created offers were `PENDING`, while the UI only rendered active and scheduled groups.
- Added status-section metadata to `OfferStatus` and render all non-empty backend status groups in Offers.
- Added spacing between Business Info tax/EIN field and category dropdown.
- Removed the inner disabled border from labeled `CustomTextField`.
- Changed global disabled input border color from primary to the theme divider color.

## Files

- `lib/features/offers/data/enum/offer_status.dart`
- `lib/features/offers/presentation/controller/offers_controller.dart`
- `lib/features/offers/presentation/widgets/list/offers_list_view.dart`
- `lib/features/business_info/presentation/widgets/business/business_info_form.dart`
- `lib/core/theme/src/input_decoration_theme.dart`
- `lib/core/widgets/textfield.dart`
- `test/features/offers/offers_screen_test.dart`
- `test/features/business_info/business_info_screen_test.dart`

## Verification

- `fvm flutter test test/features/offers/offers_screen_test.dart test/features/offers/offers_api_integration_test.dart test/features/offers/offers_architecture_test.dart test/features/business_info/business_info_screen_test.dart test/features/business_info/business_info_api_integration_test.dart test/features/enum_metadata_architecture_test.dart`
- `fvm flutter analyze`
- `git diff --check`
- `code-review-graph build`
