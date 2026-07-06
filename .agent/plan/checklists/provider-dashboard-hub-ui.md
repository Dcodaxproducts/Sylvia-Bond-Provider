# Checklist: provider-dashboard-hub-ui

> **Status:** 4/4 tasks done
> **Pattern:** Provider dashboard main hub from `Gift shop/Dashboard (Post Login Hub).png`
> **Correct pattern:** organized widget subfolders, dummy data, app tokens, `.tr`, no backend calls

---

### ~~Task 1: Red test~~ ✅
- [x] Add dashboard widget test expectations for operational summary, action buttons, metrics, performance, recent orders, and bottom nav.
- [x] Verify red with `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.

---

### ~~Task 2: Dashboard data~~ ✅
- [x] Replace placeholder module data with hub metrics, recent orders, and bottom-nav item dummy data.
- [x] Add matching English/Arabic translations.

---

### ~~Task 3: Dashboard UI widgets~~ ✅
- [x] Add organized dashboard widgets under `widgets/header/`, `widgets/summary/`, `widgets/performance/`, `widgets/orders/`, and `widgets/navigation/`.
- [x] Rebuild `ProviderDashboardScreen` to match the reference hub.

---

### ~~Task 4: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
