# Checklist: auth-api-implementation

> **Status:** 8/8 items done
> **Pattern:** Controller -> Service -> Repository -> ApiClient
> **Correct pattern:** endpoints in `Endpoints`, request models for API bodies, service returns plain models/bools

---

### ~~lib/core/utils/app_constants.dart~~ ✅
- [x] Set backend base URL to `https://gift.dcodax.net/`

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- [x] Add auth endpoint constants

---

### ~~lib/core/utils/shared_keys.dart~~ ✅
- [x] Add refresh token and user cache keys

---

### ~~lib/features/auth/data/model/auth_models.dart~~ ✅
- [x] Add auth request/response/user models

---

### ~~lib/features/auth/data/repository~~ ✅
- [x] Add auth repo interface and implementation

---

### ~~lib/features/auth/domain~~ ✅
- [x] Add auth service and binding

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] Add auth controller with login/register/guest/session state

---

### ~~Auth UI + DI~~ ✅
- [x] Register auth binding and wire login/register screens to controller
