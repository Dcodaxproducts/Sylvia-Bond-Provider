# Checklist: provider-dashboard-shell-home-body

> **Status:** 5/5 tasks done
> **Pattern:** Dashboard route is a shell with bottom nav; Home is the selected body
> **Correct pattern:** lighter typography, no stats overflow, fixed shell nav, body swaps by nav index

---

### ~~Task 1: Red test~~ ✅
- [x] Assert dashboard owns `bottomNavigationBar`.
- [x] Assert Home body is separate from the dashboard shell.
- [x] Assert bottom nav is not inside the body scrollable.
- [x] Assert selecting a non-home nav item swaps body in-place.
- [x] Assert dashboard font weights are reduced.
- [x] Verify red with `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.

---

### ~~Task 2: Shell split~~ ✅
- [x] Move current home content into `ProviderDashboardHomeScreen`.
- [x] Keep `ProviderDashboardScreen` as the `Scaffold` shell with `bottomNavigationBar`.
- [x] Add in-place placeholder body for non-home nav selections.

---

### ~~Task 3: Controller/data~~ ✅
- [x] Add selected nav item getter beside selected index.
- [x] Map nav items to home/items/orders/offers/settings body metadata.

---

### ~~Task 4: Typography/stats~~ ✅
- [x] Lower remaining dashboard text weights from w700/w800 to w500/w600.
- [x] Increase/tune stats card height to prevent overflow.

---

### ~~Task 5: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart/test files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
