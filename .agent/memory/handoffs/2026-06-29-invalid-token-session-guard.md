# Handoff: Invalid Token Session Guard

Date: 2026-06-29

## Problem

The app trusted a cached access token during Splash and opened Dashboard without backend verification. Runtime API 401 responses like `Invalid bearer token` only showed a toast because `ApiClientImpl` still had a logout TODO.

## Root Cause

- `SplashController.restoreAuthSession()` returned `true` when `splashService.hasStoredAccessToken()` was true.
- `ApiClientImpl._handleError()` parsed the backend error but did not clear session or navigate on invalid bearer responses.
- `AuthService.logout()` clears local session only after logout API success, which is not suitable when the current bearer token is already invalid.

## Fixed

- `SplashController.restoreAuthSession()` now calls `AuthService.me()` before trusting a stored access token.
- Invalid stored access token clears local session through `AuthService.clearSession()` and returns logged-out.
- Refresh-token fallback still works when no access token is stored or access verification fails.
- `AuthService.clearSession()` is now part of the service abstraction.
- `ApiClientImpl` now detects invalid-bearer/unauthenticated HTTP 401 responses and invokes a guarded unauthorized handler once per token.
- DI wires the unauthorized handler to clear auth session and route to `LoginScreen` with previous routes removed.
- `ApiClientImpl` has injectable HTTP client, connectivity checker, and error reporter for focused tests.

## Tests Added

- `test/core/api/api_client_impl_test.dart`
- `test/features/splash/splash_auth_session_test.dart`

## Verification So Far

- `fvm flutter test test/features/splash/splash_auth_session_test.dart test/core/api/api_client_impl_test.dart`
- `fvm flutter test test/features/auth/auth_api_integration_test.dart test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter test test/features/settings/settings_screen_test.dart`
- `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart`
- `fvm flutter analyze`
- `fvm flutter test`
- `code-review-graph build`

All commands above passed before this handoff was written. Full Flutter test suite result: 112/112 passing.
