# Checklist: items-screen-ui

> **Status:** 5/5 tasks done
> **Pattern:** Build `Gift shop/P-03_ Add & Manage Items.png` as the next provider app screen.
> **Correct pattern:** Items feature owns its own data, widgets, list state, and add-item form; Dashboard remains only the nav shell.

---

### ~~Task 1: Red test~~ ✅
- [x] Add a widget test for inventory list and add-item form transition.
- [x] Verify current placeholder fails.

---

### ~~Task 2: Items data~~ ✅
- [x] Add dummy item model data.
- [x] Add availability enum mapping.

---

### ~~Task 3: Inventory list UI~~ ✅
- [x] Add inventory header/search/filter row.
- [x] Add item cards with relevant product icons, stock count, price, and availability switch.
- [x] Add floating add button.

---

### ~~Task 4: Add item form UI~~ ✅
- [x] Add Basic Info fields.
- [x] Add media upload row.
- [x] Add Pricing & Inventory fields.
- [x] Add Availability card and Save Changes button.

---

### ~~Task 5: Verification and handoff~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart/test files.
- [x] `fvm dart analyze` changed Dart/test files.
- [x] `fvm flutter test test/features/items/items_screen_test.dart`.
- [x] `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
- [x] Update registry/learning log and write handoff.
