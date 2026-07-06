# Checklist: provider-sign-up-appbar-scroll-organization

> **Status:** 4/4 tasks done
> **Pattern:** AppBar-based signup wizard with fixed header/progress and scrollable step body only
> **Correct pattern:** class widgets in subfolders, `ValueNotifier`, app tokens, `AppNav`, no backend calls

---

### ~~Task 1: Red test~~ ✅
- [x] Add layout test for `AppBar`.
- [x] Add layout test for fixed progress outside the step scroll area.
- [x] Verify red with `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.

---

### ~~Task 2: Signup layout~~ ✅
- [x] Replace `AuthScreenShell` usage in `RegisterScreen` with `Scaffold` + `AppBar`.
- [x] Keep progress/header fixed below `AppBar`.
- [x] Make only the animated step body scroll.
- [x] Keep bottom actions fixed.

---

### ~~Task 3: Widget organization~~ ✅
- [x] Move shared auth widgets to `widget/shared/`.
- [x] Move signup widgets to `widget/signup/`.
- [x] Move OTP widget to `widget/otp/`.
- [x] Update imports.

---

### ~~Task 4: Verification~~ ✅
- [x] `fvm dart format --page-width 110` changed Dart files.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter test test/features/provider_dashboard/provider_dashboard_screen_test.dart`.
- [x] `fvm flutter analyze`.
- [x] `fvm flutter build apk --debug`.
