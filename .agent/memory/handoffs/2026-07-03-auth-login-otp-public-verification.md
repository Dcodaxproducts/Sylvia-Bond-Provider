# Handoff: Auth Login OTP Public Verification

## Context

- User reported login routes to OTP, but entering OTP returns `Invalid Bearer Token`.
- Backend login for unverified provider returns:
  - `success=false`
  - `error.code="EMAIL_NOT_VERIFIED"`
  - no access token.

## Root Cause

- The app used `AuthController.verifyEmail()` -> `AuthService.verifyEmail()` -> `AuthRepo.verifyEmail()`.
- `AuthRepo.verifyEmail()` calls `POST /api/v1/auth/verify-email`.
- Swagger marks `/auth/verify-email` as authenticated and bearer-token-only.
- Login OTP has no bearer token, so the request fails with missing/invalid bearer token.

## Fix

- `AuthService.verifyEmail` now requires `email` and `otp`.
- `AuthController.verifyEmail` validates the saved verification email and OTP before service call.
- `AuthServiceImpl.verifyEmail` now calls public `authRepo.verifyResetOtp` with:
  - `email`
  - `otp`
- This maps to `POST /api/v1/auth/verify-reset-otp`, which Swagger says supports password reset and unverified email verification.

## Tests

- Added service contract test:
  - account email verification uses public email OTP endpoint after unverified login.
  - asserts `verifyResetOtp` body and asserts bearer `verifyEmail` repo method is not called.
- Updated provider auth flow test to assert login OTP carries the provider email into verification.

## Verification

- `fvm flutter test test/features/auth/auth_api_integration_test.dart` passed.
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart` passed.
- `fvm flutter analyze` passed.
- `fvm flutter test` passed, 183 tests.

## Manual Follow-Up

- Login with the unverified provider.
- Enter the latest email OTP.
- Expected request path is `POST /api/v1/auth/verify-reset-otp`, not `POST /api/v1/auth/verify-email`.
