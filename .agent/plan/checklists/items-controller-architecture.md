# Checklist: items-controller-architecture

> **Status:** 5/5 tasks done
> **Pattern:** Move Items UI state from prop-drilled `ValueNotifier`s into GetX controller architecture.
> **Correct pattern:** `ItemsController` owns state/controllers, `ItemsBinding` is registered in DI, leaf widgets use `GetBuilder<ItemsController>` internally and stay const where possible.

---

### Task 1: Red test
- [x] Add architecture assertions for `ItemsBinding`, `ItemsController`, controller-owned filtering, and const leaf widgets.
- [x] Verify current implementation fails.

---

### Task 2: Controller and binding
- [x] Add `ItemsController extends GetxController implements GetxService`.
- [x] Move search/filter/list/form controllers and state into `ItemsController`.
- [x] Add `ItemsBinding`.
- [x] Register `ItemsBinding` in `get_di.dart`.

---

### Task 3: Widget wiring
- [x] Refactor `ItemsScreen` to a const shell using `GetBuilder`.
- [x] Refactor `ItemsInventoryView`, `ItemsSearchBar`, `ItemsFilterTabs`, `AddItemFormView`, and `AvailabilityCard` to use controller internally.
- [x] Remove callback/controller prop drilling from Items widgets.

---

### Task 4: Verification
- [x] Format changed Dart/test files.
- [x] Analyze changed Dart/test files.
- [x] Run Items/Dashboard/Auth tests.
- [x] Run full test/analyze/build.

---

### Task 5: Handoff
- [x] Update registry/decisions/learning log.
- [x] Write handoff note.
