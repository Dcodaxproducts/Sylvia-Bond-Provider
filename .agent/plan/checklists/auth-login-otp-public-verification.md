# Checklist: auth-login-otp-public-verification

> **Status:** 4/4 files done
> **Pattern:** login with `EMAIL_NOT_VERIFIED` has no bearer token, so OTP verification must use the public email+OTP endpoint
> **Correct pattern:** account verification from Login OTP calls `POST /auth/verify-reset-otp` with `email` and `otp`; bearer `/auth/verify-email` is only for authenticated sessions

---

### ~~test/features/auth/auth_api_integration_test.dart~~ ✅
- [x] Add failing service contract test for account email OTP using public verify-reset-otp body.

---

### ~~lib/features/auth/domain/service/*~~ ✅
- [x] Update `AuthService.verifyEmail` contract to include email.
- [x] Make `AuthServiceImpl.verifyEmail` call public `verifyResetOtp` repo method with email+otp.

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] Validate stored verification email before account OTP submit.
- [x] Pass email+otp to service.

---

### ~~test fakes/docs/handoff~~ ✅
- [x] Update auth test fakes for new service signature.
- [x] Update auth flow docs and handoff.
