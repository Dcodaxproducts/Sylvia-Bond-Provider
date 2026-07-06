# Checklist: items-practical-controls

> **Status:** 5/5 tasks done
> **Pattern:** Replace decorative Items UI shortcuts with practical Flutter controls.
> **Correct pattern:** Search/form fields are real text fields, filters are selectable controls, switches update local state, and add action uses `Scaffold.floatingActionButton`.

---

### ~~Task 1: Red test~~ ✅
- [x] Add assertions for Scaffold FAB, real search field, selectable filters, interactive item switch, real form fields, and form availability switch.
- [x] Verify the current implementation fails.

---

### ~~Task 2: Inventory controls~~ ✅
- [x] Move add action from `Stack` into `ItemsScreen` Scaffold `floatingActionButton`.
- [x] Make search a real field with `onChanged`.
- [x] Make filters selectable with local selected state.
- [x] Make item availability switches update local item state.

---

### ~~Task 3: Form controls~~ ✅
- [x] Replace decorative item form fields with actual `TextFormField`s.
- [x] Add form key/controllers where needed and dispose resources.
- [x] Make availability switch update local form state.

---

### ~~Task 4: Verification~~ ✅
- [x] Format changed Dart/test files.
- [x] Analyze changed Dart/test files.
- [x] Run `fvm flutter test test/features/items/items_screen_test.dart`.
- [x] Run dashboard/auth regression tests.
- [x] Run full test/analyze/build.

---

### ~~Task 5: Memory handoff~~ ✅
- [x] Update learning log.
- [x] Write handoff note.
