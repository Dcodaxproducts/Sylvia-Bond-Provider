# Handoff: Auth API Integration Phase 1

**Date:** 2026-06-23
**Scope:** Auth API seam hardening against live Swagger and response envelopes.

## Summary

- Refreshed Swagger from `https://gift.dcodax.net/docs-json`.
- Confirmed auth paths remain under `/api/v1/auth/...`, including provider register, login, refresh, logout, forgot/reset, email verification, guest session, sessions, and account deletion.
- Probed live endpoints:
  - Invalid login returns `success=false`, `data=null`, top-level `message`, nested `error.code/message`, and `meta.statusCode`.
  - Guest session returns direct token fields under `data`: `accessToken`, `role`, `capabilities`, `expiresAt`, and guest access fields.
- Added `test/core/api/api_error_parser_test.dart`.
- Added `test/features/auth/auth_api_integration_test.dart`.
- Fixed:
  - `ApiErrorParser` now parses list-shaped top-level and nested validation messages.
  - `LocationRequestModel.toJson()` now serializes `lat` / `lng`.
  - `SessionModel.fromJson()` now parses both direct token fields and nested `tokens`.
- Updated `docs/api/provider_api_research.md` and `docs/api/auth_flow.md` with the contract evidence.

## Architecture Notes

- No repository parsing was added.
- `AuthRepo` still accepts serialized maps/primitives and returns `ApiResult<Response>`.
- `AuthServiceImpl` still owns body serialization and response parsing.
- `SessionRepoImpl` still owns token persistence and API header syncing.

## Verification

- `fvm flutter test test/core/api/api_error_parser_test.dart` passed.
- `fvm flutter test test/features/auth/auth_api_integration_test.dart` passed.
- `fvm flutter test test/features/auth/auth_architecture_test.dart` passed.
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart` passed.
- `fvm flutter analyze` passed.
- `fvm flutter test` passed.

## Next

- Add real provider business category lookup for signup instead of placeholder `general`.
- Then run a real provider registration/login sandbox check when backend test credentials or category selection are available.
- After auth credentials are confirmed, proceed to authenticated provider profile/business info API before inventory/orders.
