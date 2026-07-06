# Checklist: provider-sign-up-wizard-ui

> **Status:** 4/4 tasks done
> **Pattern:** Provider sign-up wizard from `Gift shop/P-01_ Sign up.png`
> **Correct pattern:** class-based widgets, app tokens, `.tr` strings, `AppNav`, local wizard state, no backend calls

---

### ~~Task 1: Red test~~ ✅
- [x] Add register wizard widget test.
- [x] Verify red with `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.

---

### ~~Task 2: Signup widgets~~ ✅
- [x] Add `provider_signup_progress.dart`.
- [x] Add `provider_signup_info_card.dart`.
- [x] Add `provider_fulfillment_option_card.dart`.

---

### ~~Task 3: Register wizard~~ ✅
- [x] Update `register.dart`.
- [x] Update English/Arabic auth copy.

---

### ~~Task 4: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart files.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter analyze`.
