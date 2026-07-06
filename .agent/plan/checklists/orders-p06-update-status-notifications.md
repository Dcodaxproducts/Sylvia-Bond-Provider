# Checklist: orders-p06-update-status-notifications

> **Status:** 8/8 files/groups done
> **Pattern:** P-06 belongs to the existing Orders feature as pushed routes
> **Correct pattern:** `AppNav.push` + constructor params + controller-owned plain state + real dropdown control

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Add red coverage for P-06 model/screen files.
- [x] Assert Orders notification action opens Notifications route.
- [x] Assert Process opens Order Details route and renders timeline/items/totals.

---

### ~~lib/features/orders/data/model/~~ ✅
- [x] Add `order_details_models.dart`.
- [x] Add `order_notification_models.dart`.

---

### ~~lib/features/orders/domain/service/~~ ✅
- [x] Add detail and notification accessors to `OrdersService`.
- [x] Return dummy P-06 data from `OrdersServiceImpl`.

---

### ~~lib/features/orders/presentation/controller/orders_controller.dart~~ ✅
- [x] Add `orderDetails`, `notificationSections`, and `updateOrderStatus`.
- [x] Keep `processOrder` as controller behavior for tests/future use.

---

### ~~lib/features/orders/presentation/view/~~ ✅
- [x] Add `OrderDetailsScreen`.
- [x] Add `OrderNotificationsScreen`.

---

### ~~lib/features/orders/presentation/widgets/details/~~ ✅
- [x] Add header, summary, fulfillment dropdown, timeline, and item/totals widgets.

---

### ~~lib/features/orders/presentation/widgets/notifications/~~ ✅
- [x] Add notifications header, section, and tile widgets.

---

### ~~docs / memory~~ ✅
- [x] Update registry, decisions, learning log, handoff, and Orders API stub.
