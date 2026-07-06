# Checklist: contacts-api-implementation

> **Status:** 0/7 files done
> **Pattern:** `Controller -> Service -> Repository -> ApiClient`
> **Correct pattern:** Contacts owns contact CRUD; other features import/use Contacts owner behavior instead of duplicating contact API calls.

---

### ~~lib/features/contacts/data/model/contact_model.dart~~ ✅
- [x] Add contact request model for create/update body.
- [x] Tighten JSON mapping for `likes`, `birthday`, and `notes`.

---

### ~~lib/features/contacts/data/repository/contact_repo.dart + contact_repo_impl.dart~~ ✅
- [x] Add API-only list/detail/create/update/delete methods.

---

### ~~lib/features/contacts/domain/service/contact_service.dart + contact_service_impl.dart~~ ✅
- [x] Parse envelopes and return plain contacts/lists/bools.

---

### ~~lib/features/contacts/presentation/controller/contact_controller.dart~~ ✅
- [x] Add controller state for contacts list, search, detail, save, delete.

---

### ~~lib/features/contacts/domain/binding/contact_binding.dart + lib/core/helper/get_di.dart~~ ✅
- [x] Register Contacts stack before Calendar.

---

### ~~Contacts UI files~~ ✅
- [x] Replace `dummyContacts` in contacts screen with controller data.
- [x] Wire Add/Edit Contact to create/update APIs.
- [x] Wire Delete Contact to delete API.
- [x] Replace direct `Navigator` pops with `AppNav`.

---

### ~~Calendar Contact Ownership Cleanup~~ ✅
- [x] Remove duplicated contacts API methods from Calendar repo/service/controller.
- [x] Switch Calendar recipient picker to ContactsController.

---

### Verification
- [x] Format changed Dart files.
- [x] Run full project `dart analyze`.
- [x] Write handoff.
