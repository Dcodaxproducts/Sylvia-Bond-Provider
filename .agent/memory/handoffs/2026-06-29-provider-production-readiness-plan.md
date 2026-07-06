# Handoff: Provider Production Readiness Plan

Date: 2026-06-29

## User Request

Create a plan for all discussed provider app issues, gaps, missing screens, wrong navigation, dummy UI actions, API/UI wiring gaps, and architecture violations.

## Created

- `docs/superpowers/plans/2026-06-29-provider-production-readiness.md`
- `.agent/plan/checklists/provider-production-readiness.md`

## Updated

- `.agent/plan/active.md`
- `.agent/memory/learning_log.md`

## Main Decision Captured

Settings must be a hub only. Profile, business info, notifications, support/contact, and account/session APIs must live in their own feature folders with full `data/domain/presentation` layers. Settings may route to those screens, but must not own their repositories, services, controllers, or API models.

## Recommended Next Slice

Start with Task 1 from the plan:

1. Add `test/features/settings/settings_architecture_test.dart`.
2. Move Settings-owned profile/business/notification files into `features/profile`, `features/business_info`, and `features/notifications`.
3. Register new bindings in `lib/core/helper/get_di.dart`.
4. Keep `SettingsController` hub-only.
5. Verify with `fvm flutter test test/features/settings/settings_architecture_test.dart` and `fvm flutter analyze`.

## Notes

- No app source code was changed in this planning pass.
- The plan intentionally separates "API layer exists" from "UI action is wired".
- Do not report payout/order/item/offer APIs as completed until the visible screen action path is integrated and tested.

## 2026-06-29 Task 1 Execution Update

Completed Settings architecture boundary cleanup.

- Moved profile API/model/controller ownership into `features/profile`.
- Moved business-info API/model/controller/view ownership into `features/business_info`.
- Moved notification-preference API/model/controller/view ownership into `features/notifications`.
- Moved the shared route scaffold to `lib/core/widgets/app_route_scaffold.dart`.
- Made `SettingsRepo`, `SettingsService`, and `SettingsController` hub-only.
- Registered `ProfileBinding`, `BusinessInfoBinding`, and `NotificationsBinding` before `SettingsBinding`.
- Added `test/features/settings/settings_architecture_test.dart`.
- Split API tests into `profile`, `business_info`, and `notifications` owners.

Verification:

- `fvm flutter test test/features/settings/settings_architecture_test.dart test/features/settings/settings_api_integration_test.dart test/features/profile/profile_api_integration_test.dart test/features/business_info/business_info_api_integration_test.dart test/features/notifications/notifications_preferences_api_integration_test.dart test/features/settings/settings_screen_test.dart` passed.
- `fvm flutter analyze` passed.

## 2026-06-29 Task 2 Execution Update

Completed Edit Profile route.

- Added `EditProfileScreen`.
- Added `EditProfileForm` with widget-owned form key, text controllers, and focus nodes.
- Added `ProfileAvatarPicker` using the shared image path and a disabled edit affordance until uploads exist.
- Wired Settings `profile` row to `EditProfileScreen`.
- Kept notification preferences on the Settings `email` row.
- Added `test/features/profile/edit_profile_screen_test.dart`.

Verification:

- `fvm flutter test test/features/profile/edit_profile_screen_test.dart` passed.
- `fvm flutter test test/features/settings/settings_screen_test.dart` passed.
- `fvm flutter analyze` passed.

## 2026-06-29 Task 2 Bugfix Update

Fixed two Edit Profile / Settings identity issues found during side-by-side verification.

- Moved `ProfileAvatarPicker` out of the scrollable form and into the fixed top area of `EditProfileScreen`.
- Kept `EditProfileForm` as the scrollable form-only body with widget-owned controllers/focus nodes.
- Split `SettingsProfileHeaderContent` under the Settings hub widgets folder.
- Settings profile header now uses `HomeController.dashboard.provider.businessName` when Settings is rendered inside Dashboard after Home has initialized, without triggering Settings-owned business/profile APIs.
- Direct Settings mounts and lazy-only Home registrations still fall back to `ProfileController.profile.nameKey`.
- `ProfileModel` now prefers provider/business name when that field is present in a profile envelope.

Verification:

- `fvm flutter test test/features/settings/settings_screen_test.dart test/features/profile/profile_api_integration_test.dart test/features/profile/edit_profile_screen_test.dart` passed.
- `fvm flutter analyze` passed.

## 2026-06-29 Task 2 Avatar Picker Update

Fixed the Edit Profile avatar tap.

- Added `image_picker` and iOS camera/photo usage strings.
- Added shared `features/uploads` data/domain/presentation layers for presigned upload, raw bytes PUT, and upload completion.
- Registered `UploadsBinding` before `ProfileBinding`.
- Added `ProfileAvatarSourceSheet.show()` for camera/gallery selection.
- Made `ProfileAvatarPicker` tappable and added an upload loading overlay.
- Wired `EditProfileScreen` to pick an image, upload it to `provider-avatars`, and then patch `avatarUrl` through `ProfileController.updateProfile`.
- Set DI-owned `GetBuilder` listeners in Settings/Profile to `autoRemove: false` after route tests exposed controller auto-removal during navigation.

Verification:

- `fvm flutter analyze` passed.
- `fvm flutter test test/features/uploads/uploads_api_integration_test.dart test/features/profile/edit_profile_screen_test.dart test/features/profile/profile_api_integration_test.dart test/features/settings/settings_screen_test.dart` passed with 15/15 tests.

Backend note:

- Live `POST /api/v1/uploads/presigned-url` currently returned backend 500 for the QA provider because the backend audit log insert referenced a missing `admin_audit_logs.event_id` column. The UI path is now wired and will show upload failure instead of silently doing nothing until the backend issue is fixed.

## 2026-06-29 Task 3 Notifications Update

Completed the shared Notifications feature slice.

- Added notification filter/type enums and focused list/query/item/summary models.
- Added list, summary, mark-read, mark-all-read, action, and preferences methods through `NotificationsRepo -> NotificationsService -> NotificationsController`.
- Kept `NotificationsController` lazy: it does not call APIs from `onInit`; routes trigger their own loading.
- Added `NotificationsScreen` with list summary, filter tabs, skeleton initial state, empty/retry state, read/read-all behavior, and order action support.
- Kept `NotificationPreferencesScreen` under `features/notifications` and made it load preferences only on route entry.
- Wired Home bell to all notifications and Orders bell to `NotificationType.order`.
- Left `OrderNotificationsScreen` as legacy fallback only; new routing uses the shared notifications feature.
- Added `docs/api/notifications_api.md`.

Verification:

- `fvm flutter analyze` passed.
- `fvm flutter test test/features/notifications/notifications_api_integration_test.dart test/features/notifications/notifications_preferences_api_integration_test.dart test/features/notifications/notifications_screen_test.dart test/features/home/home_api_integration_test.dart test/features/orders/orders_screen_test.dart test/features/settings/settings_screen_test.dart` passed.
