# Handoff: auth-login-register-stuck-flow-verification

**Date:** 2026-07-04
**Status:** Complete

## Scope

Verified and hardened login/register/OTP flows so users do not get trapped on OTP because public auth endpoints send stale bearer headers.

## Root Cause

`ApiClientImpl.updateHeader('', ...)` still created `Authorization: Bearer `, and public auth calls also inherited any stale token loaded from prefs. Public endpoints such as login/register/verify-reset-otp could therefore receive an invalid bearer and respond with `Invalid bearer token`.

## Changes

- `ApiClientImpl.updateHeader()` now omits `Authorization` when token is empty.
- Public auth endpoints strip `Authorization` before sending, even if prefs contain a stale token.
- Protected/provider endpoints still send bearer tokens.
- Added tests for stale-bearer omission and protected bearer preservation.
- Added widget-flow tests proving:
  - failed account OTP verification stays on OTP, resets loading, and can retry successfully.
  - failed provider registration stays on step 3, resets loading, and can retry successfully.
- Added project lesson to `.agent/memory/learning_log.md`.

## Verification

- RED confirmed:
  - `fvm flutter test test/core/api/api_client_impl_test.dart`
  - Failed because `auth/verify-reset-otp` still sent `Authorization`.
- GREEN:
  - `fvm dart format --page-width 110 lib/core/api/api_client_impl.dart test/core/api/api_client_impl_test.dart test/features/auth/provider_auth_flow_test.dart`
  - `fvm flutter test test/core/api/api_client_impl_test.dart`
  - `fvm flutter test test/features/auth/auth_api_integration_test.dart test/features/auth/provider_auth_flow_test.dart test/features/auth/auth_architecture_test.dart`
  - `fvm flutter analyze`
  - `fvm flutter test`
  - `git diff --check`
