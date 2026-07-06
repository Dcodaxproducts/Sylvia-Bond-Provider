# Checklist: provider-dashboard-copy-user-bottom-nav

> **Status:** 4/4 tasks done
> **Pattern:** Copy user-app `DashboardBottomNav` style into provider dashboard shell
> **Correct pattern:** `Scaffold.extendBody`, direct bottom nav, 70sp pill, primary shadow, 41sp circular icon items

---

### ~~Task 1: Red test~~ ✅
- [x] Update dashboard test to expect user-app bottom nav dimensions, shadow, no border, and circular item sizing.
- [x] Verify red with `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.

---

### ~~Task 2: Widget copy/adapt~~ ✅
- [x] Adapt `ProviderDashboardBottomNav` from user-app `DashboardBottomNav`.
- [x] Keep provider nav data/icons and controller tap handling.

---

### ~~Task 3: Shell alignment~~ ✅
- [x] Use `Scaffold.extendBody`.
- [x] Make bottom nav direct `bottomNavigationBar`, not wrapped with extra padding/safe area.

---

### ~~Task 4: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart/test files.
- [x] `fvm dart analyze` changed Dart/test files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
