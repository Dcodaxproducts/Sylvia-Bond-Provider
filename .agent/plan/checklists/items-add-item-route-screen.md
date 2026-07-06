# Checklist: items-add-item-route-screen

> **Status:** 5/5 tasks done
> **Pattern:** Add Item must be a separate route screen, not an in-tab body state.
> **Correct pattern:** `ItemsScreen` inventory tab uses `AppNav.push(const AddItemScreen())`; `AddItemScreen` lives in `presentation/view`; form submit uses `PrimaryButton`; form-local state stays in widgets.

---

### Task 1: Red test
- [x] Add test requiring `add_item_screen.dart`, `AppNav.push`, no `AddItemFormView`, no `isAddingItem`/`showAddItem`, and `PrimaryButton`.
- [x] Verify test fails against old in-tab form swap.

---

### Task 2: Route screen
- [x] Add `AddItemScreen` under `presentation/view`.
- [x] Move form state/controllers into `AddItemScreen`.
- [x] Delete old `AddItemFormView`.
- [x] Route FAB through `AppNav.push(const AddItemScreen())`.

---

### Task 3: Existing widgets
- [x] Replace local save `ElevatedButton` with `PrimaryButton`.
- [x] Use existing `PrimaryFAB` for add action.
- [x] Replace dashboard home action buttons with `PrimaryOutlineButton` and `PrimaryButton`.
- [x] Move add-form availability toggle to local `ValueNotifier` state.

---

### Task 4: Verification
- [x] Format changed Dart/test files.
- [x] Analyze changed Dart/test files.
- [x] Run Items/Dashboard/Auth tests.
- [x] Run full analyze/test/build.

---

### Task 5: Handoff
- [x] Update registry/decisions/learning log.
- [x] Write handoff note.
