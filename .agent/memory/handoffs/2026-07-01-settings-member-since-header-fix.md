# Handoff: Settings Member Since Header Fix

## Scope

- Fixed Settings tab header clipping where `member_since_oct_2023` rendered too close to / beyond the app-bar bottom.
- Increased `SettingsScreen` `AppTabAppBar` height from `212` to `240`.
- Added a regression assertion that compares the member-since text bottom against the app-bar bottom.
- Updated Settings tests to fully ensure target rows are visible before tapping, because the taller fixed header reduces body viewport height.

## Root Cause

`SettingsTabHeader` contains a title row, notification button, avatar, display name, handle, and member-since line. The previous `212` app-bar height left insufficient vertical room for the full profile header, so the final text could be clipped.

## Verification

- Red check before fix: `fvm flutter test test/features/settings/settings_screen_test.dart` failed on the new member-since bounds assertion.
- Green check after fix: `fvm flutter test test/features/settings/settings_screen_test.dart` passed `7/7`.
- `fvm flutter analyze` passed with no issues.
