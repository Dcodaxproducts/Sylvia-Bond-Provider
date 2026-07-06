# Handoff: Provider Dashboard iOS Bottom Nav Spacing

## Summary

Adjusted the provider dashboard bottom nav so it sits above the iOS home indicator.

## Changes

- `ProviderDashboardBottomNav` now adds `MediaQuery.paddingOf(context).bottom` to its bottom margin.
- Existing pill height, radius, primary shadow, and circular icon sizing remain unchanged.
- Added a widget test that simulates an iOS-style `34` bottom safe area and verifies the margin.

## Verification

- `fvm dart format --page-width 110 lib/features/provider_dashboard/presentation/widgets/navigation/provider_dashboard_bottom_nav.dart test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm dart analyze lib/features/provider_dashboard/presentation/widgets/navigation/provider_dashboard_bottom_nav.dart test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter analyze`

## Notes

- Flutter still prints the existing iOS CocoaPods/SPM migration warning during analyze/test.
