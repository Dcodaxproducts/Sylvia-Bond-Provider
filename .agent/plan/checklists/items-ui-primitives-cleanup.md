# Checklist: items-ui-primitives-cleanup

> **Status:** 5/5 tasks done
> **Pattern:** Remove Flutter UI primitives from `ItemsController`.
> **Correct pattern:** Forms/search widgets own `TextEditingController`, `GlobalKey<FormState>`, focus/unfocus behavior, and disposal; `ItemsController` owns plain feature state only.

---

### Task 1: Red test
- [x] Add architecture test blocking `TextEditingController`, `GlobalKey<FormState>`, and `FocusManager` in `ItemsController`.
- [x] Verify the test fails against current code.

---

### Task 2: Controller cleanup
- [x] Remove form/search controllers and form key from `ItemsController`.
- [x] Keep only plain state: list/form mode, search query, selected filter, inventory data, form availability.
- [x] Remove controller-side form validation/unfocus logic.

---

### Task 3: Widget ownership
- [x] Move search `TextEditingController` into `ItemsSearchBar`.
- [x] Move form key and field controllers into `AddItemFormView`.
- [x] Keep widgets const at construction by using `StatefulWidget` state for owned primitives.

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
