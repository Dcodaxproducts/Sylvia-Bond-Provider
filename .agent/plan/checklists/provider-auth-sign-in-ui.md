# Checklist: provider-auth-sign-in-ui

> **Status:** 5/5 tasks done
> **Pattern:** Provider sign-in UI from `Gift shop/P-01_ Sign In.png`
> **Correct pattern:** class-based widgets, app tokens, `.tr` strings, `AppNav`, no backend calls

---

### ~~Task 1: Red tests~~ ✅
- [x] Add `test/features/auth/provider_auth_flow_test.dart`.
- [x] Verify red with `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.

---

### ~~Task 2: Shared auth widgets~~ ✅
- [x] Add `auth_screen_shell.dart`.
- [x] Add `auth_header.dart`.
- [x] Add `auth_back_button.dart`.
- [x] Update `logo_widget.dart`.

---

### ~~Task 3: Sign in~~ ✅
- [x] Update `login.dart`.
- [x] Update English/Arabic auth copy.

---

### ~~Task 4: Reset flow~~ ✅
- [x] Update `forget_screen.dart`.
- [x] Update `otp.dart`.
- [x] Update `reset_screen.dart`.
- [x] Update `success_screen.dart`.

---

### ~~Task 5: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart files.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
