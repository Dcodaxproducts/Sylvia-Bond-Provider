# Checklist: orders-p05-ui

> **Status:** 5/5 steps done
> **Pattern:** dummy-data-first provider feature matching `Gift shop/P-05_ View Assigned Orders.png`
> **Correct pattern:** complete `data/domain/presentation` scaffold, Dashboard owns bottom nav, Orders tab owns filters/cards/barcode FAB

---

### ~~test/features/orders/orders_screen_test.dart~~ ✅
- [x] Add red tests for architecture scaffold, controller filters, app-wrapper usage, list UI, status switching, and process action.

---

### ~~lib/features/orders/data + domain + controller~~ ✅
- [x] Add order status enum, dummy models, empty repo, dummy service, binding, and `OrdersController`; register binding in `get_di.dart`.

---

### ~~lib/features/orders/presentation/widgets~~ ✅
- [x] Build header, status filter tabs, summary stats, order card, item avatar row, and barcode FAB.

---

### ~~lib/features/orders/presentation/view/orders_screen.dart~~ ✅
- [x] Replace placeholder with P-05 assigned orders screen using controller state and `Scaffold.floatingActionButton`.

---

### ~~assets/languages + docs~~ ✅
- [x] Add required translations, API note, registry/decisions/learning/handoff, and run verification.

## Verification

- [x] `dart format --page-width 110 lib/features/orders/presentation/widgets/order_item_avatar_row.dart lib/features/orders/presentation/widgets/assigned_order_card.dart test/features/orders/orders_screen_test.dart`
- [x] `dart format --page-width 110 lib/core/design/app_radius.dart lib/core/widgets/primary_fab.dart lib/core/helper/get_di.dart lib/features/orders test/features/orders/orders_screen_test.dart`
- [x] `jq empty assets/languages/en.json assets/languages/ar.json`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test test/features/orders/orders_screen_test.dart`
- [x] `fvm flutter test`
- [x] `fvm flutter build apk --debug`
- [x] `git diff --check`
- [x] `code-review-graph build`
