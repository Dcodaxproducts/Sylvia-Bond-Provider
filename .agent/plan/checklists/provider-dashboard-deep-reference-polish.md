# Checklist: provider-dashboard-deep-reference-polish

> **Status:** 5/5 tasks done
> **Pattern:** Deep visual alignment with `Gift shop/Dashboard (Post Login Hub).png`
> **Correct pattern:** outline-only surfaces, relevant icons, reference radii/heights, lighter typography, avatar header, icon-only bottom nav

---

### ~~Task 1: Red test~~ ✅
- [x] Add assertions for no dashboard card/nav shadows, reference icons, filled CTA text color, header font weight, and icon-only nav.
- [x] Verify red with `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.

---

### ~~Task 2: Data/icon mapping~~ ✅
- [x] Map metric icons to the reference: bag/check, bag/timer, ticket/offer, inventory/briefcase.
- [x] Map nav icons to dashboard/items/orders/offers/settings instead of profile-style icons.

---

### ~~Task 3: Header/actions/cards~~ ✅
- [x] Rebuild header avatar/bell sizes and font weights closer to reference.
- [x] Tune action button heights, radii, text weights, and filled button text color.
- [x] Remove shadows from metric, performance, order, and nav surfaces.

---

### ~~Task 4: Recent orders/nav polish~~ ✅
- [x] Render recent orders as individual outlined tiles with reference-style thumbnails.
- [x] Make bottom nav icon-only with circular selected state.

---

### ~~Task 5: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart/test files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
