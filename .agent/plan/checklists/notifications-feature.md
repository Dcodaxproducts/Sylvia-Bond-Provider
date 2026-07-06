# Checklist: notifications-feature

> **Status:** 5/5 files/groups done
> **Pattern:** shared notifications list/preference feature under `features/notifications`
> **Correct pattern:** `Controller -> Service -> Repository -> ApiClient`, Home/Orders bells route to shared `NotificationsScreen`

---

### Tests
- [x] Add failing notification API integration tests.
- [x] Add failing notifications screen and route tests.
- [x] Update Orders route test to expect shared notification screen.

---

### ~~Models And Enums~~ ✅
- [x] Add notification filter/type enums with stable API metadata.
- [x] Add notification list, query, item, and summary models.
- [x] Export focused model files through `models.dart`.

---

### ~~Data And Domain~~ ✅
- [x] Add repo methods for list, summary, read one, read all, and action.
- [x] Add service parsing/serialization for list, summary, read, and action use cases.
- [x] Keep preferences support intact.

---

### ~~Presentation~~ ✅
- [x] Extend `NotificationsController` with list, summary, filter, type, read, read-all, and action state.
- [x] Make preferences screen load preferences on route entry only.
- [x] Add shared `NotificationsScreen` and feature widgets.

---

### ~~Route Wiring And Verification~~ ✅
- [x] Home bell opens all notifications.
- [x] Orders bell opens notifications filtered by `NotificationType.order`.
- [x] Run focused notification/home/orders tests.
- [x] Run `fvm flutter analyze`.
