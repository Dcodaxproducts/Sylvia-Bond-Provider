# Checklist: dashboard-cart-notification-search

> **Status:** 8/8 files done
> **Pattern:** consumer dashboard uses real marketplace/cart/notification APIs
> **Correct pattern:** endpoints in `Endpoints`; repo returns `ApiResult<Response>`; service returns plain models/lists; controllers own loading state

---

### ~~lib/features/home/presentation/controller/home_controller.dart~~ ✅
- ~~Fix stuck loading with `try/finally`, track loaded empty product lists, add search loading/results~~

---

### ~~lib/features/home + category views~~ ✅
- ~~Pass category id/slug to product lists, wire real home search, add bottom nav padding~~

---

### ~~lib/core/utils/endpoints.dart~~ ✅
- ~~Replace old cart endpoints and add notification endpoints~~

---

### ~~lib/features/gifts/data/model/cart_item_model.dart~~ ✅
- ~~Replace dummy cart model with API cart/summary models~~

---

### ~~lib/features/gifts/data/repository + domain/service~~ ✅
- ~~Add cart repo/service methods for fetch, update quantity, delete item, clear~~

---

### ~~lib/features/gifts/presentation/controller/cart_controller.dart + binding~~ ✅
- ~~Load cart from backend and call cart APIs for quantity/delete/clear~~

---

### ~~lib/features/gifts/presentation/view/cart_screen.dart~~ ✅
- ~~Show API cart loading/error/empty states and backend totals/images~~

---

### ~~lib/features/notification~~ ✅
- ~~Add notification API stack and wire notification screen to backend list/read/read-all~~
