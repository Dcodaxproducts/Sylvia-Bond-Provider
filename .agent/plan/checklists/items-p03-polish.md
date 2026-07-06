# Checklist: items-p03-polish

> **Status:** 5/5 steps done
> **Pattern:** route-based Add Item, shared app controls, dummy-data-first Items architecture
> **Correct pattern:** form primitives stay in widgets, feature state in `ItemsController`, app wrappers for fields/images/buttons

---

### ~~test/features/items/items_screen_test.dart~~ ✅
- [x] Add red tests for `ItemFormField` using `CustomTextField`, inventory cards using `AppImage` image data, and valid save returning from `AddItemScreen`.

---

### ~~lib/core/widgets/textfield.dart~~ ✅
- [x] Add optional inner field key support so wrapper-based form fields remain testable and focusable.

---

### ~~lib/features/items/presentation/widgets/form/item_form_field.dart~~ ✅
- [x] Replace raw `TextFormField` with `CustomTextField` while preserving label, validation, read-only, suffix icon, and multi-line behavior.

---

### ~~lib/features/items/data/model/item_models.dart + inventory_item_card.dart~~ ✅
- [x] Move inventory visuals from symbolic `IconData` fields to image asset data and render thumbnails through `AppImage`.

---

### ~~lib/features/items/presentation/view/add_item_screen.dart~~ ✅
- [x] On valid submit, unfocus and use `AppNav.back()` so the separate route behaves like a completed add flow.

---

## Verification

- [x] `dart format --page-width 110` on changed Dart files
- [x] `fvm flutter analyze`
- [x] `fvm flutter test test/features/items/items_screen_test.dart`
- [x] `fvm flutter test`
- [x] `fvm flutter build apk --debug`
- [x] `git diff --check`
- [x] `code-review-graph build`

Warnings observed:
- Flutter still prints the iOS CocoaPods/Swift Package Manager migration warning.
- Android debug build still prints the Kotlin Gradle Plugin future-compatibility warning.
