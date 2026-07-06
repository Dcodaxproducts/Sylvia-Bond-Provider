# Handoff: provider dashboard reference alignment

## Status

Complete. The dashboard hub was adjusted after visual review against the provided screenshot.

## Root Cause

- Metric cards used `mainAxisExtent: 116.sp` while each card had `16.sp` padding, a 34.sp icon row, a large value, and a label. This left too little vertical room and produced the screenshot's `BOTTOM OVERFLOWED BY 3.1 PIXELS` error.
- The bottom nav was inside a `Positioned` widget in a `Stack`, so it floated over Recent Orders instead of appearing after the order card like the reference.

## Changed

- Increased metric grid card extent to `136.sp`.
- Replaced metric-card `spaceBetween` layout with fixed token gaps so labels have stable room.
- Moved `ProviderDashboardBottomNav` into the dashboard scroll content below Recent Orders.
- Updated `provider_dashboard_screen_test.dart` to assert:
  - no layout exception after initial pump,
  - metric cards have enough height,
  - dashboard bottom nav is not inside `Positioned`.
- Updated registry wording and learning log.

## Verification

- `fvm dart format --page-width 110` changed files
- `fvm dart analyze` targeted dashboard screen/test and metric widgets
- `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Flutter still prints the existing iOS CocoaPods/SPM migration warning.
- APK build still prints the existing future Kotlin Gradle Plugin migration warning.
