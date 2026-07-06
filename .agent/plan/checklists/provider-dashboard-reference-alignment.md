# Checklist: provider-dashboard-reference-alignment

> **Status:** 4/4 tasks done
> **Pattern:** Align dashboard hub with provided reference screenshot
> **Correct pattern:** no metric-card overflow, nav follows Recent Orders, card heights match content, verification is fresh

---

### ~~Task 1: Red test~~ ✅
- [x] Add regression expectations for no layout overflow and non-positioned dashboard nav.
- [x] Verify red with `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.

---

### ~~Task 2: Layout fix~~ ✅
- [x] Increase metric card/grid vertical room and tighten internal spacing without clipping labels.
- [x] Move dashboard bottom nav into scroll content below Recent Orders so it does not overlay order rows.

---

### ~~Task 3: Reference polish~~ ✅
- [x] Tune bottom spacing around Recent Orders/nav to match the provided design hierarchy.
- [x] Keep widgets class-based and organized in existing dashboard subfolders.

---

### ~~Task 4: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart/test files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
