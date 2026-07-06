# Checklist: provider-dashboard-ios-bottom-nav-spacing

> **Status:** 4/4 tasks done
> **Pattern:** Bottom navigation should keep user-app visual style while respecting iOS bottom safe area.
> **Correct pattern:** Use a modest capped bottom margin for iOS instead of adding the full safe-area inset.

---

### ~~Task 1: Red test~~ ✅
- [x] Add a widget test with iOS-style bottom padding.
- [x] Verify current fixed margin fails.

---

### ~~Task 2: Fix nav margin~~ ✅
- [x] Add a capped iOS bottom margin to `ProviderDashboardBottomNav`.
- [x] Keep the existing 70sp pill, shadow, and circular icon sizing unchanged.

---

### ~~Task 3: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed files.
- [x] `fvm dart analyze` changed files.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter analyze`.

---

### ~~Task 4: Handoff~~ ✅
- [x] Log project lesson.
- [x] Write handoff.
