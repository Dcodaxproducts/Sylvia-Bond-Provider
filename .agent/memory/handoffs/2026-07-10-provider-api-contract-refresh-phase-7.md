# Handoff: Provider API Contract Refresh Phase 7

**Date:** 2026-07-10
**Status:** Phase 7 complete. 7/8 phases done.
**Next:** Phase 8 - Docs, final handoff, and full verification.

## Completed

- Added `DocumentsScreen` with a real `Scaffold` and fixed `AppRouteAppBar`.
- Document APIs start only when the Documents route opens.
- Definitions and provider submissions continue to load in parallel.
- Added initial shimmer, empty/retry state, pull-to-refresh, and outlined document cards.
- Added required and optional labels.
- Added pending, approved, rejected, and unknown status badges.
- Added upload and re-upload actions through a static bottom sheet.
- Sheet owns picker state and uses `UploadPicker` with `UploadFolder.providerDocuments`.
- Uploaded URLs call `DocumentsController.submitDocument` or `updateDocument` directly.
- Picker state is cleared before and after each sheet session.
- Added controller merging so empty `/my` state does not hide remaining definitions after the first submission.
- Added the `documents` Settings tile and route.
- Confirmed Settings open makes zero Documents calls; route open makes one definitions and one submissions call.
- Added English and Arabic UI strings.
- No dummy data was added.

## Verification

- Focused Documents API/UI, UploadPicker, Settings, and no-dummy suite - passed, 26 tests.
- `fvm flutter analyze` - no issues.
- `git diff --check` - passed.
- `code-review-graph update --brief` - graph updated successfully.

## Live Verification Boundary

- Widget tests verify the complete picker URL -> submit/re-upload UI path with recording services.
- No live provider document was POSTed or PATCHed because that would mutate the approved provider account.

## Existing Blocker

- Gift category lookup still returns HTTP 403 for the approved provider role.
