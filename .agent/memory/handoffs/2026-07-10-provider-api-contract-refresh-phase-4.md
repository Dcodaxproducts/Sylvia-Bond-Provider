# Handoff: Provider API Contract Refresh Phase 4

**Date:** 2026-07-10
**Status:** Phase 4 complete. 4/8 phases done.
**Next:** Phase 5 — Provider Documents API layer.

## Completed

- Restricted `BusinessInfoRequestModel` to current Swagger PATCH fields:
  - `businessName`
  - `legalName`
  - `taxId`
  - `businessCategoryId`
  - `email`
  - `phone`
  - `businessAddress`
  - `fulfillmentMethods`
- Removed unsupported request fields and constructor parameters.
- Kept `BusinessInfoModel.fromJson` tolerant of legacy response fields.
- Added a supported `businessAddress` form field.
- Removed editable Website, Service Area, Headquarters, structured Store Address, Business Hours, and Automatic Order Acceptance UI.
- Deleted unreferenced `StoreAddressFields`, `BusinessHoursEditor`, and `BusinessDay` presentation metadata.
- Preserved the re-approval warning and forced fresh-login behavior after successful update.

## Verification

- `fvm flutter test test/features/business_info/business_info_api_integration_test.dart` — passed.
- `fvm flutter test test/features/business_info/business_info_screen_test.dart` — passed.
- `fvm flutter analyze` — no issues.
- `git diff --check` — passed.

## Existing Blocker

- Gift category lookup still returns HTTP 403 for the approved provider role.
