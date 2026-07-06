# Checklist: auth-unverified-login

> **Status:** 6/6 files done
> **Pattern:** API client preserves structured error metadata; service returns plain auth result to controller
> **Correct pattern:** controller gets a plain auth login status, view handles navigation with constructor-based routes

---

### ~~lib/core/api/api_result.dart~~ ✅
- [x] Add optional error code and user verified metadata to `Failure`.
- **Depends on:** nothing

---

### ~~lib/core/api/error.dart~~ ✅
- [x] Parse nested `error.code` and `error.user_verified`.
- **Depends on:** API response shape

---

### ~~lib/core/api/api_client_impl.dart~~ ✅
- [x] Populate structured failure metadata from response body.
- **Depends on:** error parser

---

### ~~lib/features/auth/data/model/auth_models.dart~~ ✅
- [x] Add plain login result model with success and email-not-verified status.
- **Depends on:** auth service contract

---

### ~~lib/features/auth/domain/service/auth_service.dart + auth_service_impl.dart~~ ✅
- [x] Return login result model and map `EMAIL_NOT_VERIFIED` / `user_verified: 0`.
- **Depends on:** failure metadata

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart + view/login.dart~~ ✅
- [x] Expose unverified login status and route to OTP screen when login hits unverified email.
- **Depends on:** service login result
