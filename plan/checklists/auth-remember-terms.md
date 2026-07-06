# Checklist: auth-remember-terms

> **Status:** 7/7 files done
> **Pattern:** auth UI state lives in `AuthController` with `GetBuilder`
> **Correct pattern:** persist simple auth preferences with `SharedPreferences`; keep UI text in translations

---

### ~~lib/core/utils/shared_keys.dart~~ ✅
- [x] Add remembered login preference keys.
- **Depends on:** nothing

---

### ~~lib/core/utils/app_constants.dart~~ ✅
- [x] Add dummy terms URL constant.
- **Depends on:** nothing

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] Inject prefs, load remembered credentials, toggle remember/terms, persist credentials after successful login.
- **Depends on:** shared keys

---

### ~~lib/features/auth/domain/binding/auth_binding.dart~~ ✅
- [x] Pass `SharedPreferences` into `AuthController`.
- **Depends on:** controller constructor

---

### ~~lib/features/auth/presentation/view/login.dart~~ ✅
- [x] Wire remember checkbox to controller.
- **Depends on:** controller state

---

### ~~lib/features/auth/presentation/view/register.dart~~ ✅
- [x] Wire terms checkbox, add linked terms text, disable signup until accepted.
- **Depends on:** controller state

---

### ~~assets/languages/en.json + assets/languages/ar.json~~ ✅
- [x] Add terms sentence translation fragments.
- **Depends on:** register text keys
