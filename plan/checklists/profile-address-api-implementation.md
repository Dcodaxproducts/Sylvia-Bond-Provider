# Checklist: profile-address-api-implementation

> **Status:** 15/15 files done
> **Pattern:** `Controller -> Service -> Repository -> ApiClient`
> **Correct pattern:** endpoint constants in `Endpoints`, repo returns `ApiResult<Response>`, service parses plain models, controller owns UI state.

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- [x] Add customer address endpoint constants.

---

### ~~lib/features/profile/data/model/profile_models.dart~~ ✅
- [x] Add profile model, profile update request, address model, address request.

---

### ~~lib/features/profile/data/repository/profile_repo.dart~~ ✅
- [x] Add profile/address repository contract.

---

### ~~lib/features/profile/data/repository/profile_repo_impl.dart~~ ✅
- [x] Implement profile/address API calls.

---

### ~~lib/features/profile/domain/service/profile_service.dart~~ ✅
- [x] Add profile/address service contract.

---

### ~~lib/features/profile/domain/service/profile_service_impl.dart~~ ✅
- [x] Parse API envelopes into plain models.

---

### ~~lib/features/profile/presentation/controller/profile_controller.dart~~ ✅
- [x] Add profile/address UI state and actions.

---

### ~~lib/features/profile/domain/binding/profile_binding.dart~~ ✅
- [x] Register profile repo/service/controller.

---

### ~~lib/core/helper/get_di.dart~~ ✅
- [x] Add `ProfileBinding()`.

---

### ~~lib/features/auth/data/repository/auth_repo.dart~~ ✅
- [x] Add delete-account API contract.

---

### ~~lib/features/auth/data/repository/auth_repo_impl.dart~~ ✅
- [x] Implement delete-account API call.

---

### ~~lib/features/auth/domain/service/auth_service.dart~~ ✅
- [x] Add delete-account service contract.

---

### ~~lib/features/auth/domain/service/auth_service_impl.dart~~ ✅
- [x] Delete account and clear local session.

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] Add delete-account controller action.

---

### ~~UI consumers~~ ✅
- [x] Wire dashboard/profile/edit/personal-info/settings to new controller where obvious.
