# Checklist: settings-profile-ui

> **Status:** 7/7 files done
> **Pattern:** Settings tab becomes Profile/Settings hub with pushed settings routes
> **Correct pattern:** `settings` owns data/domain/presentation, Dashboard only swaps the tab body, route screens use `AppNav`

---

### ~~test/features/settings/settings_screen_test.dart~~ ✅
- [x] Add red tests for settings layer scaffold, profile hub, controller toggles, dashboard tab rendering, and pushed settings routes.

---

### ~~lib/features/settings/data~~ ✅
- [x] Add settings models, notification toggle model, support/privacy content, and empty no-backend repository scaffold.

---

### ~~lib/features/settings/domain~~ ✅
- [x] Add service and binding, then register `SettingsBinding` in `core/helper/get_di.dart`.

---

### ~~lib/features/settings/presentation/controller~~ ✅
- [x] Add `SettingsController` with plain profile/settings/toggle state only; no Flutter UI primitives.

---

### ~~lib/features/settings/presentation/view + widgets~~ ✅
- [x] Replace placeholder with profile hub and add User Settings, Business Info, Change Password, Contact Us, and Privacy Policy route screens.

---

### ~~translations + dashboard wiring~~ ✅
- [x] Add missing en/ar keys and keep Dashboard as a simple nav shell.

---

### ~~docs + verification~~ ✅
- [x] Add `docs/api/settings_api.md`, update registry/decisions/learning log/handoff, format, analyze, focused/full tests, diff check, and CRG build.
