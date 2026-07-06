# Handoff: Uploads Reusable Picker

## Date
2026-06-30

## Scope
Provider Production Readiness Task 6: reusable upload picker infrastructure.

## Completed
- Added `UploadPickerItemStatus` and `UploadPickerItemModel`.
- Extended `UploadsController` with picker-id state:
  - selected items
  - max-count checks
  - per-item upload success/failure
  - removal
  - uploaded public URL getters
- Added `UploadPicker` with widget-owned `ImagePicker`, add button, previews, remove controls, max-count disabled state, failed upload display, and `onChanged` URL emission.
- Kept avatar `uploadFile` flow intact.
- Added `test/features/uploads/uploads_picker_test.dart`.
- Added `docs/api/uploads_api.md`.
- Updated registry, decisions, learning log, active plan, and readiness checklists.

## Verification
- `find lib/features/uploads test/features/uploads -name '*.dart' -print0 | xargs -0 fvm dart format --page-width 110` — passed, 16 files, 0 changed.
- `fvm flutter test test/features/uploads/uploads_api_integration_test.dart test/features/uploads/uploads_picker_test.dart` — passed, 6 tests.
- `fvm flutter analyze` — passed, no issues found.
- `code-review-graph build` — passed, 105 files parsed, 547 nodes, 2230 edges.

## Notes
- Current picker supports image media through `image_picker`.
- Document/file attachment support still needs a package/UX decision.
- Items/Chat/Support must consume `UploadPicker.onChanged` URLs in their own request models during their slices.
