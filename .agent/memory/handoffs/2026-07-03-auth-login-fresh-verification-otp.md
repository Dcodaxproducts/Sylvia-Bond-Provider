# Handoff: Auth Login Fresh Verification OTP

Date: 2026-07-03

## Problem

After backend fixed login, the app routed unverified login to OTP, but entering `123456` returned `Invalid or expired OTP`.

## Root Cause

Live API sequence showed the app was opening OTP without generating a fresh verification code:

1. `POST /api/v1/auth/login` for `shafiquecbl@gmail.com` returned `EMAIL_NOT_VERIFIED`.
2. `POST /api/v1/auth/verify-reset-otp` with `123456` returned `Invalid or expired OTP`.
3. `POST /api/v1/auth/resend-verification-email` returned success.
4. `POST /api/v1/auth/verify-reset-otp` with `123456` then returned `Email verified successfully`.
5. Login after verification returned `success=true`, `isVerified=true`, `isApproved=true`.

The public OTP endpoint also returned `Invalid or expired OTP` when called with a bad bearer header, so stale Authorization headers were not the cause.

## Fix

- `AuthController.login` now trims the attempted email, stores it when login returns `EMAIL_NOT_VERIFIED`, calls `AuthService.resendVerificationEmail(email)`, and only sets `loginNeedsEmailVerification=true` when the fresh verification request succeeds.
- `provider_auth_flow_test.dart` now asserts unverified login requests a fresh verification email before OTP verification.
- `docs/api/auth_flow.md` documents that OTP screen must only open after a fresh verification request.
- `docs/api/provider_test_account.md` records the latest verified/approved Gmail QA login state without saving tokens.

## Verification

- `fvm flutter test test/features/auth/provider_auth_flow_test.dart --plain-name 'unverified login opens account verification flow'`
- `fvm flutter analyze`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart test/features/auth/auth_api_integration_test.dart`
- `fvm flutter test`
