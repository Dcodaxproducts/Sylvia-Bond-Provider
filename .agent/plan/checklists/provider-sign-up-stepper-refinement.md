# Checklist: provider-sign-up-stepper-refinement

> **Status:** 4/4 tasks done
> **Pattern:** One sign-up screen with fixed animated stepper header and reversible local wizard steps
> **Correct pattern:** `ValueNotifier`, class widgets, `AppNav`, no backend calls

---

### ~~Task 1: Red test~~ ✅
- [x] Add widget test for step back navigation.
- [x] Add expectations that there is one fixed progress header.
- [x] Verify red with `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.

---

### ~~Task 2: Stepper ownership~~ ✅
- [x] Update `ProviderSignupProgress` to animate progress updates.
- [x] Remove progress widgets from individual step widgets.
- [x] Move progress/header ownership into `RegisterScreen`.

---

### ~~Task 3: Back behavior and animated body~~ ✅
- [x] Allow `AuthBackButton` custom callback.
- [x] Make step 2/3 back return to previous step.
- [x] Animate only the changing step body.

---

### ~~Task 4: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart files.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter analyze`.
