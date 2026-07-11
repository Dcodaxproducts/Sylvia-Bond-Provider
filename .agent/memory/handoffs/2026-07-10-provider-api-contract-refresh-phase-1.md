# Handoff: Provider API Contract Refresh Phase 1

**Date:** 2026-07-10
**Status:** Phase 1 complete. 1/8 phases done.
**Next:** Phase 2 — live access check for gift categories with an approved provider token.

## Completed

- Replaced provider business category dropdown route with `/api/v1/provider-business-categories?lookup=true`.
- Replaced gift category dropdown route with `/api/v1/gift-categories?lookup=true`.
- Kept `/api/v1/provider/inventory/lookup` unchanged.
- Removed obsolete category `/lookup` endpoint constants.
- Added provider document endpoint constants for later phases.
- Updated category and items API contract tests.
- Updated registry, decision log, active plan, and execution checklist.

## Verification

- `fvm flutter test test/features/categories/category_api_integration_test.dart` — passed.
- `fvm flutter test test/features/items/items_api_integration_test.dart` — passed.
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart` — passed.
- `fvm flutter test test/features/business_info/business_info_screen_test.dart` — passed.
- `fvm flutter analyze` — no issues.
- `git diff --check` — clean.

## Notes

- Project remains pinned to Flutter `3.41.9` in `.fvmrc`.
- Phase 2 must verify provider-role access to `/api/v1/gift-categories?lookup=true`; Swagger previously marked this route as protected.
