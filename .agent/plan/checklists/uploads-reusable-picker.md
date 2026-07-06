# Checklist: uploads-reusable-picker

> **Status:** 5/5 groups done
> **Pattern:** reusable media picker backed by `UploadsController`, with widget-owned platform picking and controller-owned selected/uploaded state
> **Correct pattern:** `UploadPicker` owns `ImagePicker`/UI events, `UploadsController` owns plain upload selection state, feature screens consume emitted public URLs

---

### ~~Tests~~ ✅
- [x] Add red tests for upload picker architecture/file boundaries.
- [x] Add red tests for controller selected-file state, max-count handling, removal, success URLs, and failed upload state.
- [x] Add red widget test for add button, selected preview, remove button, loading/error state, and `onChanged` URLs.

---

### ~~Data And Controller~~ ✅
- [x] Add focused picker item/status model under `features/uploads/data/model/`.
- [x] Add controller state map/list for reusable picker instances.
- [x] Keep Flutter picker primitives out of controller.
- [x] Preserve existing single-file `uploadFile` flow for avatar.

---

### ~~UI~~ ✅
- [x] Add `UploadPicker` in `features/uploads/presentation/widgets/upload_picker.dart`.
- [x] Use real buttons/InkWell controls, preview thumbnails, remove controls, and max-count disabled state.
- [x] Expose selected uploaded public URLs through callback.
- [x] Use feature-owned widget state for `ImagePicker`.

---

### ~~Docs And Memory~~ ✅
- [x] Update registry, readiness checklist, active plan, and implementation plan.
- [x] Add upload picker decision/lesson/handoff.

---

### ~~Verification~~ ✅
- [x] Run `fvm flutter test test/features/uploads/uploads_api_integration_test.dart test/features/uploads/uploads_picker_test.dart`.
- [x] Run `fvm flutter analyze`.
- [x] Run `code-review-graph build`.
