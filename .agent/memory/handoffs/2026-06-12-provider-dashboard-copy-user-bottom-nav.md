# Handoff: Provider Dashboard Copy User Bottom Nav

## Summary

Copied the Sylvia-Bond user app bottom navigation pattern into the provider dashboard shell.

## Changes

- `ProviderDashboardScreen` now uses `Scaffold.extendBody: true`.
- `ProviderDashboardScreen` passes `ProviderDashboardBottomNav` directly to `bottomNavigationBar`.
- `ProviderDashboardBottomNav` now matches the user app floating pill pattern: 70sp pill, primary shadow, rounded radius, icon-only circular items, and active primary fill.
- Kept provider-specific nav items and controller-driven body switching.
- Used `20.sp` inter-item spacing and `14.sp` vertical padding so the provider nav fits the 375-wide test canvas and keeps 41sp items circular.
- Dashboard widget test now asserts the copied bottom nav shape and shell placement.

## Verification

- `fvm dart format --page-width 110 test/features/provider_dashboard/provider_dashboard_screen_test.dart lib/features/provider_dashboard/presentation/widgets/navigation/provider_dashboard_bottom_nav.dart lib/features/provider_dashboard/presentation/view/provider_dashboard_screen.dart`
- `fvm dart analyze lib/features/provider_dashboard/presentation/widgets/navigation/provider_dashboard_bottom_nav.dart lib/features/provider_dashboard/presentation/view/provider_dashboard_screen.dart test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Flutter prints an existing iOS CocoaPods/SPM migration warning.
- Debug APK build prints an existing Kotlin Gradle Plugin future-compatibility warning.
