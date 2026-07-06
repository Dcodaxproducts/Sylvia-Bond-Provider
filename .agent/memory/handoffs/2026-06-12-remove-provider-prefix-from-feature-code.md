# Handoff: Remove Provider Prefix From Feature Code

## Summary

Removed repeated provider prefixes from app-local feature folders, file names, and class names.

## Changes

- `features/provider_dashboard` -> `features/dashboard`
- `features/provider_home` -> `features/home`
- `features/provider_items` -> `features/items`
- `features/provider_orders` -> `features/orders`
- `features/provider_offers` -> `features/offers`
- `features/provider_settings` -> `features/settings`
- Renamed app-local symbols to `DashboardScreen`, `DashboardController`, `HomeScreen`, `HomeData`, `ItemsScreen`, `OrdersScreen`, `OffersScreen`, and `SettingsScreen`.
- Updated core navigation, DI, splash restore flow, dashboard tests, and auth flow tests.
- Kept package/app identity as `sylvia_bond_provider`.

## Verification

- `fvm dart format --page-width 110` changed Dart/test files
- `fvm dart analyze` changed Dart/test files
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Auth signup widgets still use `provider_signup_*` names because they describe provider onboarding copy inside the `auth` feature, not top-level feature ownership.
- Flutter still prints the existing iOS CocoaPods/SPM warning.
- Debug APK build still prints the existing future Kotlin Gradle Plugin warning.
