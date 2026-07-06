# Handoff: provider dashboard deep reference polish

## Status

Complete. Dashboard hub was reworked closer to `Gift shop/Dashboard (Post Login Hub).png` after visual feedback.

## Changed

- Removed shadows from metric, performance, recent-order, and bottom-nav surfaces.
- Tuned radii to smaller outline cards/buttons where the reference uses tighter corners.
- Rebuilt the top header away from the gift-logo block into a compact circular provider avatar, lighter greeting, w700 business name, and smaller outlined bell.
- Fixed CTA buttons:
  - 48sp height
  - smaller radius
  - lighter label weight
  - filled `Create Offer` text/icon explicitly white.
- Updated metric icons:
  - Today's Orders: `Iconsax.bag_tick`
  - Pending Orders: `Iconsax.bag_timer`
  - Active Offers: `Iconsax.ticket_discount`
  - Total Items: `Iconsax.briefcase`
- Updated nav icons and made bottom nav icon-only with circular selected state.
- Rendered recent orders as separate outlined tiles instead of one shared card with divider.
- Replaced letter thumbnails with product-relevant icons until real product images are available.

## Tests Added

`test/features/provider_dashboard/provider_dashboard_screen_test.dart` now asserts:

- business name weight is w700,
- filled CTA text is white,
- action button height meets reference floor,
- metric icons match reference intent,
- metric/performance/nav surfaces have no box shadows,
- bottom nav is icon-only.

## Verification

- `fvm dart analyze lib/features/provider_dashboard test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Existing Flutter CocoaPods/SPM migration warning still appears.
- Existing Kotlin Gradle Plugin future-migration warning still appears during APK build.
- Product order thumbnails are still code-drawn placeholders because this repo has no Nike/Sony product bitmap assets yet.
