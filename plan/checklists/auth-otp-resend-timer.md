# Checklist: auth-otp-resend-timer

> **Status:** 7/7 files done
> **Pattern:** `Controller -> Service -> Repository -> ApiClient`; local UI countdown uses `ValueNotifier`, not `setState`
> **Correct pattern:** resend OTP via `Endpoints.authResendOtp`, restart 59s countdown after successful resend

---

### ~~lib/features/auth/presentation/mixin/auth_preference_mixin.dart~~ ✅
- [x] Move remember-me state/persistence out of oversized auth controller.
- **Depends on:** existing shared keys

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] Use preference mixin, track verification email, add resend OTP controller method.
- **Depends on:** mixin, service method

---

### ~~lib/features/auth/data/model/auth_models.dart~~ ✅
- [x] Add resend OTP request model.
- **Depends on:** endpoint payload

---

### ~~lib/features/auth/data/repository/auth_repo.dart + auth_repo_impl.dart~~ ✅
- [x] Add `resendOtp` API call.
- **Depends on:** request model

---

### ~~lib/features/auth/domain/service/auth_service.dart + auth_service_impl.dart~~ ✅
- [x] Add plain bool `resendOtp` service method.
- **Depends on:** repo method

---

### ~~lib/features/auth/presentation/view/otp.dart~~ ✅
- [x] Add moving timer and wire resend button to controller.
- **Depends on:** controller method

---

### ~~assets/languages/en.json + assets/languages/ar.json~~ ✅
- [x] Add dynamic timer/success messages.
- **Depends on:** OTP view/controller text keys
