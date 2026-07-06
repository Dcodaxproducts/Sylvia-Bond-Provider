# Notification Preferences API Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Wire Settings notification preferences to `GET/PATCH /api/v1/notifications/preferences` while keeping the current provider UI layout.

**Architecture:** Keep the existing Settings feature boundary. `SettingsController` owns draft toggle state and save loading state, `SettingsService` parses/serializes preferences, and `SettingsRepo` only calls `ApiClient` with endpoint constants and map bodies.

**Tech Stack:** Flutter, GetX, existing `ApiResult<Response>` API layer, existing Settings widgets, `fvm flutter test`, `fvm flutter analyze`.

---

### Task 1: Failing Settings API Tests

**Files:**
- Modify: `test/features/settings/settings_api_integration_test.dart`

- [x] **Step 1: Add failing repository/service/controller expectations**

Add tests proving:
- `SettingsRepo` calls `Endpoints.notificationPreferences` for GET/PATCH.
- `SettingsService` parses provider nested preference groups.
- `SettingsController.saveNotificationPreferences()` serializes the current draft toggles.

- [x] **Step 2: Run test to verify RED**

Run:

```bash
fvm flutter test test/features/settings/settings_api_integration_test.dart
```

Expected: fail because notification preference methods/models do not exist yet.

---

### Task 2: Data Boundary

**Files:**
- Modify: `lib/features/settings/data/model/notification_setting_model.dart`
- Create: `lib/features/settings/data/model/notification_preferences_request_model.dart`
- Modify: `lib/features/settings/data/model/models.dart`
- Modify: `lib/features/settings/data/model/settings_data.dart`

- [x] **Step 1: Add stable API mapping to `NotificationSettingModel`**

Each setting keeps its translation keys plus `apiGroup` and `apiKey`, matching Swagger fields:
- `providerOrderAlerts.newOrders`
- `providerOrderAlerts.orderCancellations`
- `providerOrderAlerts.orderDelays`
- `providerAccountActivity.securityAlerts`
- `providerAccountActivity.loginFromNewDevice`
- `providerMarketingUpdates.weeklyPerformanceSummary`
- `providerMarketingUpdates.newFeatureAnnouncements`
- `providerMarketingUpdates.promotionalOffers`

- [x] **Step 2: Add request model**

Create `NotificationPreferencesRequestModel` with three map fields and `fromSettings()`/`toJson()` so repositories still receive maps only.

- [x] **Step 3: Run format/analyze for changed model files**

Run:

```bash
dart format --page-width 110 lib/features/settings/data/model/notification_setting_model.dart lib/features/settings/data/model/notification_preferences_request_model.dart lib/features/settings/data/model/models.dart lib/features/settings/data/model/settings_data.dart
fvm flutter analyze
```

Expected: zero analyzer errors from the model changes.

---

### Task 3: Repo And Service API Wiring

**Files:**
- Modify: `lib/features/settings/data/repository/settings_repo.dart`
- Modify: `lib/features/settings/data/repository/settings_repo_impl.dart`
- Modify: `lib/features/settings/domain/service/settings_service.dart`
- Modify: `lib/features/settings/domain/service/settings_service_impl.dart`

- [x] **Step 1: Add repo methods**

Add:
- `getNotificationPreferences()`
- `updateNotificationPreferences(Map<String, dynamic> body)`

Both return `ApiResult<Response>`.

- [x] **Step 2: Add service methods**

Add:
- `Future<List<NotificationSettingModel>> getNotificationPreferences()`
- `Future<List<NotificationSettingModel>?> updateNotificationPreferences({required NotificationPreferencesRequestModel request})`

Service parses nested backend data into the existing ordered settings list and falls back to dummy settings only on failed GET.

- [x] **Step 3: Run format/analyze**

Run:

```bash
dart format --page-width 110 lib/features/settings/data/repository/settings_repo.dart lib/features/settings/data/repository/settings_repo_impl.dart lib/features/settings/domain/service/settings_service.dart lib/features/settings/domain/service/settings_service_impl.dart
fvm flutter analyze
```

Expected: zero analyzer errors from the repo/service changes.

---

### Task 4: Controller And UI Save Flow

**Files:**
- Modify: `lib/features/settings/presentation/controller/settings_controller.dart`
- Create: `lib/features/settings/presentation/widgets/user_settings/notification_settings_save_bar.dart`
- Modify: `lib/features/settings/presentation/view/user_settings_screen.dart`

- [x] **Step 1: Load notification preferences**

`loadSettings()` loads profile, business info, and notification preferences into `SettingsData`.

- [x] **Step 2: Save notification preferences**

Add `isSavingNotificationPreferences` and `saveNotificationPreferences()`. Save builds `NotificationPreferencesRequestModel.fromSettings(_notificationSettings)`, calls the service, updates draft state on success, and returns `bool`.

- [x] **Step 3: Wire Save Changes button**

Replace local `AppNav.back` save button with `NotificationSettingsSaveBar`, which shows loading and only pops after successful save.

- [x] **Step 4: Run format/analyze**

Run:

```bash
dart format --page-width 110 lib/features/settings/presentation/controller/settings_controller.dart lib/features/settings/presentation/widgets/user_settings/notification_settings_save_bar.dart lib/features/settings/presentation/view/user_settings_screen.dart
fvm flutter analyze
```

Expected: zero analyzer errors from controller/UI changes.

---

### Task 5: Verification And Docs

**Files:**
- Modify: `docs/api/settings_api.md`
- Modify: `.agent/plan/checklists/notification-preferences-api.md`
- Create: `.agent/memory/handoffs/2026-06-29-notification-preferences-api.md`

- [x] **Step 1: Run focused tests**

```bash
fvm flutter test test/features/settings/settings_api_integration_test.dart
fvm flutter test test/features/settings/settings_screen_test.dart
```

Expected: all tests pass.

- [x] **Step 2: Run full analyzer**

```bash
fvm flutter analyze
```

Expected: zero analyzer errors.

- [x] **Step 3: Update docs and handoff**

Record implemented endpoints and behavior.
