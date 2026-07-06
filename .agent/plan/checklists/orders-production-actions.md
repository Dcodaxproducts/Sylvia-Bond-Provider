# Checklist: orders-production-actions

> **Status:** 7/7 groups done
> **Pattern:** production-ready order actions with controller-owned state and widget-owned form primitives
> **Correct pattern:** `OrdersController -> OrdersService -> OrdersRepo -> ApiClient`, no no-op order controls, route screens load their own detail/timeline/checklist data

---

### ~~Tests~~ ✅
- [x] Add red tests for full backend status metadata and status parsing.
- [x] Add red tests for action DTO serialization for accept/reject/update/fulfill.
- [x] Add red tests for details route loading timeline/checklist.
- [x] Add red tests for action sheet submit paths.
- [x] Add red tests for checklist toggle API path.
- [x] Add red test that Orders tab has no back button and no barcode no-op FAB.

---

### ~~Data And Models~~ ✅
- [x] Expand `AssignedOrderStatus` to Swagger statuses, including `all`.
- [x] Preserve query status and action status serialization despite Swagger `READY_TO_FULFILL` / `READY_FOR_PICKUP` inconsistency.
- [x] Add `OrderChecklistModel.copyWith`.
- [x] Keep backend parsing inside response models, not enum helpers.

---

### ~~Controller~~ ✅
- [x] Split large action/checklist concerns into mixins if needed.
- [x] Add reject-reason loading state.
- [x] Add action loading state and generic action runner.
- [x] Load details, timeline, and checklist for detail route.
- [x] Add checklist item toggle action.

---

### ~~UI~~ ✅
- [x] Remove route back button from Orders tab header.
- [x] Remove barcode no-op FAB until scanner/manual lookup is approved.
- [x] Make list Process open order action sheet.
- [x] Make detail more button open order action sheet.
- [x] Add reject reason sheet with backend reasons.
- [x] Add tracking fields for fulfill/status actions.
- [x] Add checklist card with real toggle controls.

---

### ~~Notifications~~ ✅
- [x] Keep Orders bell routed to shared `NotificationsScreen(initialType: NotificationType.order)`.
- [x] Remove reliance on legacy local order notification route for active flow.

---

### ~~Docs And Memory~~ ✅
- [x] Update `docs/api/orders_api.md`.
- [x] Update provider readiness checklist and plan.
- [x] Update registry/decisions/learning/handoff.

---

### ~~Verification~~ ✅
- [x] Run `fvm flutter test test/features/orders/orders_api_integration_test.dart`.
- [x] Run `fvm flutter test test/features/orders/orders_screen_test.dart`.
- [x] Run `fvm flutter analyze`.
- [x] Run `code-review-graph build`.
