# Checklist: auth-form-validation

> **Status:** 5/5 items done
> **Pattern:** Shared validator class in `core/utils`, form keys owned by controller
> **Correct pattern:** `Form` + `CustomTextField.validator` + translated validation messages

---

### ~~lib/core/utils/app_form_validator.dart~~ ✅
- [x] Add reusable form validation class

---

### ~~lib/imports.dart~~ ✅
- [x] Export validator utility

---

### ~~lib/features/auth/presentation/controller/auth_controller.dart~~ ✅
- [x] Add form keys and validate before API calls

---

### ~~Login/Register Views~~ ✅
- [x] Wrap fields with forms and attach validators

---

### ~~assets/languages~~ ✅
- [x] Add validation message translations
