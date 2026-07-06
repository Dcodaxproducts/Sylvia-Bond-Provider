# Checklist: provider-feature-boundaries-and-nav-spacing

> **Status:** 5/5 tasks done
> **Pattern:** Dashboard owns only nav shell; Home and every selected tab live in separate feature folders.
> **Correct pattern:** `provider_dashboard` imports feature screens, `provider_home` owns home data/widgets, iOS nav lift is capped.

---

### ~~Task 1: Red tests~~ ✅
- [x] Update iOS bottom nav test to expect modest safe-area spacing.
- [x] Update dashboard test to expect separate feature screens.
- [x] Verify current code fails.

---

### ~~Task 2: Split home feature~~ ✅
- [x] Move home screen, home widgets, and home data models to `features/provider_home`.
- [x] Rename home classes away from `ProviderDashboard*`.

---

### ~~Task 3: Split other tab bodies~~ ✅
- [x] Create separate placeholder screens for provider items, orders, offers, and settings.
- [x] Remove dashboard-owned placeholder body from tab body selection.

---

### ~~Task 4: Dashboard shell cleanup~~ ✅
- [x] Keep dashboard controller/nav data only.
- [x] Keep dashboard screen as `Scaffold` shell with bottom nav and feature body selection.
- [x] Cap iOS bottom nav lift.

---

### ~~Task 5: Verification and handoff~~ ✅
- [x] `fvm dart format --page-width 110` changed files.
- [x] `fvm dart analyze` changed files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
- [x] Update registry/decisions/learning log.
- [x] Write handoff.
