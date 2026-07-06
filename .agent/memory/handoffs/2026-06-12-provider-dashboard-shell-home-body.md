# Handoff: provider dashboard shell and home body

## Status

Complete. Dashboard is now a shell with a fixed `Scaffold.bottomNavigationBar`, and the post-login hub content lives in `ProviderDashboardHomeScreen`.

## Changed

- Added `ProviderDashboardHomeScreen` for the Home tab body.
- Added `ProviderDashboardPlaceholderBody` for in-place non-home tab placeholders.
- Updated `ProviderDashboardScreen` to:
  - own the `bottomNavigationBar`,
  - render Home body when selected index is 0,
  - render placeholder body for Items, Orders, Offers, and Settings,
  - switch body via `ProviderDashboardController.selectNavItem`.
- Updated nav data with body title/subtitle keys.
- Added `selectedNavItem` getter.
- Increased metric grid card extent to `152.sp` to stop stats-card overflow.
- Reduced all provider dashboard text weights to w600 or lighter.
- Updated dashboard widget test to assert shell/body split and nav body switching.

## Verification

- `fvm dart format --page-width 110 lib/features/provider_dashboard test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm dart analyze lib/features/provider_dashboard test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Existing iOS CocoaPods/SPM migration warning still appears.
- Existing Kotlin Gradle Plugin future-migration warning still appears during APK build.
