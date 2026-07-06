# Checklist: auth-architecture-correction

> **Status:** 6/6 areas done
> **Pattern:** auth screens must submit through `AuthController -> AuthService -> AuthRepo`, widgets live in `presentation/widgets/`, and form primitives stay in widget state.
> **Correct pattern:** route widgets own form keys/controllers, controller owns plain auth state/use-case calls, service owns parsing, repositories stay thin.

---

### Tests
- [x] Add failing widget tests for forgot/reset/signup service calls.
- [x] Add architecture guard for plural `presentation/widgets/`.

---

### Auth Controller
- [x] Add plain-state methods for forgot password, reset OTP verify/resend, reset password, and change password.
- [x] Remove stale accepted-terms gate from provider signup submit path.

---

### Forgot / OTP / Reset
- [x] Convert forgot/reset routes to form-owning stateful widgets.
- [x] Route reset password flow through controller methods before navigation.

---

### Signup
- [x] Submit final signup step through `AuthController.register`.
- [x] Validate current step before advancing/submitting.
- [x] Reduce signup widget parameter plumbing.

---

### Widget Structure
- [x] Move auth extracted widgets from `presentation/widget/` to `presentation/widgets/`.
- [x] Remove stale/dead auth route/widget files.

---

### Verification
- [x] `dart format --page-width 110` on changed Dart files.
- [x] `fvm flutter test test/features/auth/auth_architecture_test.dart`.
- [x] `fvm flutter test test/features/auth/provider_auth_flow_test.dart`.
- [x] `fvm flutter analyze`.
- [x] Update registry/decisions/learning log/handoff.
