# Handoff: Provider API Contract Refresh Phase 6

**Date:** 2026-07-10
**Status:** Phase 6 complete. 6/8 phases done.
**Next:** Phase 7 - Provider Documents UI and Settings route.

## Completed

- Added `file_picker` 11.0.2 for provider document selection.
- Kept `ImagePicker` behavior unchanged for profile and item media.
- Added provider-document selection for PDF, DOC, DOCX, JPEG, and PNG.
- Kept picker APIs and platform file objects inside presentation widgets.
- Kept `UploadsController` limited to plain upload state and upload orchestration.
- Extended `UploadFolder` with picker mode, allowed extensions, and localized label/error metadata.
- Added focused `UploadPickerAddButton` and `UploadPickerPreview` widgets.
- Added document previews with file name, content type, document icon, loading, failure, and remove states.
- Reused the existing presigned URL -> raw bytes -> complete upload flow.
- Added English and Arabic document picker labels.
- No dummy data was added.

## Verification

- `fvm flutter test test/features/uploads/uploads_picker_test.dart` - passed, 5 tests.
- `fvm flutter test test/features/uploads/uploads_api_integration_test.dart` - passed, 3 tests.
- `fvm flutter test test/features/items/items_screen_test.dart` - passed, 9 tests.
- `fvm flutter test test/production/no_dummy_data_contract_test.dart` - passed, 2 tests.
- `fvm flutter analyze` - no issues.
- `git diff --check` - passed.
- `code-review-graph update --brief` - graph updated successfully.

## Live Verification Boundary

- No live provider document was uploaded in this phase.
- Phase 7 will map document definitions to upload controls, submit uploaded URLs, and expose the route from Settings.

## Existing Blocker

- Gift category lookup still returns HTTP 403 for the approved provider role.
