# Handoff: notification preferences API

Date: 2026-06-29

## Scope

Wired Settings notification preferences to the live authenticated notification preferences API.

## Implemented

- Added provider preference API metadata to `NotificationSettingModel`.
- Added `NotificationPreferencesRequestModel` to serialize provider groups:
  - `providerOrderAlerts`
  - `providerAccountActivity`
  - `providerMarketingUpdates`
- Added Settings repository methods for `GET/PATCH /api/v1/notifications/preferences`.
- Added Settings service parsing/serialization for preference envelopes.
- Updated `SettingsController` to load preferences and save draft toggle changes.
- Replaced local-only `UserSettingsScreen` Save Changes behavior with `NotificationSettingsSaveBar`.
- Updated Settings and audit docs to remove stale local-only notification preference claims.

## Live Check

- `POST /api/v1/auth/login` with the approved Gmail QA provider returned `success=true`.
- `GET /api/v1/notifications/preferences` returned `success=true` and provider groups:
  - `providerOrderAlerts`: `newOrders`, `orderCancellations`, `orderDelays`
  - `providerAccountActivity`: `loginFromNewDevice`, `securityAlerts`
  - `providerMarketingUpdates`: `newFeatureAnnouncements`, `promotionalOffers`, `weeklyPerformanceSummary`
- No token was saved.
- PATCH was not live-mutated; request serialization is covered by tests.

## Verification

```bash
fvm flutter test test/features/settings/settings_api_integration_test.dart
fvm flutter test test/features/settings/settings_screen_test.dart
fvm flutter analyze
```

All passed.

## Next Recommended Slice

Edit Profile is the next small independent feature:

- Add dedicated Settings profile route.
- Wire `PATCH /api/v1/auth/me`.
- Keep avatar upload unavailable until shared upload/media infrastructure exists.
