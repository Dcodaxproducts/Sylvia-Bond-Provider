# Checklist: notification-preferences-api

> **Status:** 5/5 tasks done
> **Scope:** Wire Settings notification preferences to live `GET/PATCH /api/v1/notifications/preferences`.
> **Correct pattern:** Controller owns draft/loading state. Service parses/serializes models. Repository calls `ApiClient` only and receives maps only.

---

### ~~Task 1: Failing tests~~ ✅
- [x] Add repo/service/controller expectations to `test/features/settings/settings_api_integration_test.dart`.
- [x] Run focused settings API test and confirm RED.

---

### ~~Task 2: Data boundary~~ ✅
- [x] Add API group/key mapping to `NotificationSettingModel`.
- [x] Add `NotificationPreferencesRequestModel`.
- [x] Export model and update dummy settings.
- [x] Format/analyze changed model files.

---

### ~~Task 3: Repo/service wiring~~ ✅
- [x] Add repo interface/implementation methods for notification preferences.
- [x] Add service interface/implementation methods for notification preferences.
- [x] Format/analyze changed repo/service files.

---

### ~~Task 4: Controller/UI save flow~~ ✅
- [x] Load notification preferences in `SettingsController.loadSettings()`.
- [x] Add save loading state and `saveNotificationPreferences()`.
- [x] Wire `UserSettingsScreen` save button to API through a feature widget.
- [x] Format/analyze changed controller/UI files.

---

### ~~Task 5: Verification/docs~~ ✅
- [x] Run focused settings tests.
- [x] Run `fvm flutter analyze`.
- [x] Update settings API docs.
- [x] Write handoff.
