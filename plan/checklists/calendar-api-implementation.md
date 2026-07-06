# Checklist: calendar-api-implementation

> **Status:** 0/8 files done
> **Pattern:** `Controller -> Service -> Repository -> ApiClient`
> **Correct pattern:** repos return `ApiResult<Response>`, services parse models, controllers own UI state

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- [x] Add customer event CRUD/calendar/reminder endpoint constants.
- [x] Add customer contacts endpoint constants needed for recipient selection.

---

### ~~lib/features/calendar/data/enum/calendar_event_enums.dart~~ ✅
- [x] Add event type/reminder enums with API value and UI mapping helpers.

---

### ~~lib/features/calendar/data/model/event_model.dart~~ ✅
- [x] Replace dummy-only model with JSON/request/reminder/contact parsing while preserving UI fields.

---

### ~~lib/features/contacts/data/model/contact_model.dart~~ ✅
- [x] Add `fromJson` support so Calendar recipient selection can use real contacts.

---

### ~~lib/features/calendar/data/repository/calendar_repo.dart + calendar_repo_impl.dart~~ ✅
- [x] Add thin API-only repository methods for event list/calendar/detail/create/update/delete/reminders/contacts.

---

### ~~lib/features/calendar/domain/service/calendar_service.dart + calendar_service_impl.dart~~ ✅
- [x] Add service methods that unwrap `ApiResult<Response>` and return plain models/lists/bools.

---

### ~~lib/features/calendar/domain/binding/calendar_binding.dart + lib/core/helper/get_di.dart~~ ✅
- [x] Register Calendar repo/service/controller with `Get.lazyPut`.

---

### ~~lib/features/calendar/presentation/controller/calendar_controller.dart~~ ✅
- [x] Add GetxService controller for selected/focused day, filters, loading states, CRUD, reminders, contacts.

---

### ~~Calendar UI files~~ ✅
- [x] Replace dummy data and direct local mutations with `GetBuilder<CalendarController>`.
- [x] Wire Add Event and Reminder Settings screens to controller/API.
- [x] Replace direct `Navigator` pops with `AppNav`.

---

### Verification
- [x] Run changed Dart file format.
- [x] Run full project `dart analyze`.
- [x] Write final handoff.
