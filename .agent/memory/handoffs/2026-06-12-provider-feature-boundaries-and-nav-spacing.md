# Handoff: Provider Feature Boundaries And Nav Spacing

## Summary

Moved Home out of Dashboard and made Dashboard a nav shell only. Reduced the iOS floating nav lift.

## Changes

- `provider_dashboard` now owns only nav data, nav controller state, shell screen, and bottom nav.
- Home data/screen/widgets moved to `features/provider_home`.
- Added separate placeholder feature screens:
  - `features/provider_items/presentation/view/provider_items_screen.dart`
  - `features/provider_orders/presentation/view/provider_orders_screen.dart`
  - `features/provider_offers/presentation/view/provider_offers_screen.dart`
  - `features/provider_settings/presentation/view/provider_settings_screen.dart`
- Removed dashboard-owned placeholder body/screen files.
- Dashboard body selection now switches on `ProviderDashboardNavDestination`.
- iOS bottom nav margin is capped at `20.sp` instead of adding the full safe-area inset.

## Verification

- `fvm dart format --page-width 110` changed Dart/test files
- `fvm dart analyze` changed Dart/test files
- `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Flutter still prints the existing iOS CocoaPods/SPM migration warning.
- Debug APK build still prints the existing future Kotlin Gradle Plugin warning.
