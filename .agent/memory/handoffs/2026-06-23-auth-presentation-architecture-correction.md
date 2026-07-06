# Handoff: Auth Presentation Architecture Correction

## Summary

Auth presentation flows now follow the project architecture instead of prototype-only navigation.

## Changes

- Added `AuthPasswordMixin` for forgot password, reset OTP resend/verify, reset password, and change-password service calls.
- Removed stale `acceptedTerms` gate from provider signup submit.
- Converted `ForgetScreen` and `ResetScreen` to form-owning stateful routes with validators/controllers disposed in widget state.
- Updated `OtpScreen` password-reset flow to verify OTP before pushing `ResetScreen(email, otp)`.
- Updated `RegisterScreen` to validate each step and call `AuthController.register` before routing home.
- Added `SignupFormState` as a presentation-only holder for signup form keys/controllers/notifiers.
- Moved auth widgets to `presentation/widgets/` and removed stale `ChangePassword` / `OtpBox` auth files.
- Expanded auth tests so forgot/reset/signup must call the auth service and singular `presentation/widget/` fails architecture tests.

## Verification

- `fvm flutter test test/features/auth/auth_architecture_test.dart` — passed
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart` — passed
- `fvm flutter analyze` — passed
- `fvm flutter test` — passed
