# Checklist: auth-login-fresh-verification-otp

> **Status:** 3/3 files done
> **Pattern:** unverified login must generate a fresh email verification OTP before OTP entry
> **Correct pattern:** `Controller -> Service -> Repository -> ApiClient`; controller owns flow state and service owns API boundary

---

### ~~test/features/auth/provider_auth_flow_test.dart~~ ✅
- [x] Assert unverified login requests `resendVerificationEmail` for the attempted email before OTP verification.

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] When login returns `emailNotVerified`, persist verification email and call `authService.resendVerificationEmail`.
- [x] Navigate to OTP only when the fresh verification request succeeds.

---

### ~~docs/api/auth_flow.md + handoff~~ ✅
- [x] Document login email verification requires a fresh resend before OTP entry.
