# Handoff: auth-boundary-cleanup

## Status

Complete.

## What changed

- Added `test/features/auth/auth_architecture_test.dart`.
- Split auth models into focused files and made `models.dart` an export barrel.
- Removed single-field auth request wrappers.
- Added `RegisterRequestModel` for provider registration body shape.
- Kept `ResetPasswordRequestModel` because reset has 3 fields.
- Changed `AuthRepo` to accept serialized body maps/primitives only and return `ApiResult<Response>`.
- Moved request serialization into `AuthServiceImpl`.
- Moved login form key/controllers from `AuthController` into `LoginScreen`.
- Moved signup email/password controllers into `RegisterScreen`.
- Changed `AuthPreferenceMixin` to store remembered credential strings instead of requiring text controllers.

## Verified

- `fvm flutter test test/features/auth/auth_architecture_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`

## Next

Start Phase 2 from `.agent/plan/checklists/provider-api-integration.md`: add `ApiErrorParser` coverage for list-shaped backend messages, then add provider endpoint constants/shared envelope parsing only where repeated service parsing needs it.
