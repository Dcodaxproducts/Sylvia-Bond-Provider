# Handoff: Provider API Contract Refresh Phase 3

**Date:** 2026-07-10
**Status:** Phase 3 complete. 3/8 phases done.
**Next:** Phase 4 — Business Info PATCH cleanup.

## Completed

- Made `firstName` and `lastName` required in `RegisterRequestModel`.
- Removed legacy `name` from the provider registration model and JSON.
- Removed unsupported `autoAcceptOrders` from the provider registration model and JSON.
- Replaced signup username with separate first-name and last-name fields.
- Updated `SignupFormState` controllers, request construction, and disposal.
- Removed automatic order acceptance from onboarding step 3.
- Added English and Arabic first/last name hints; corrected shared Arabic first/last name labels.
- Updated API contract and signup flow tests.

## Verification

- `fvm flutter test test/features/auth/auth_api_integration_test.dart` — passed.
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart` — passed.
- `fvm flutter test test/features/auth/auth_architecture_test.dart` — passed.
- `fvm flutter analyze` — no issues.

## Notes

- Signup still submits supported fulfillment methods.
- Automatic order acceptance must remain absent from onboarding until backend exposes a supported provider endpoint.
- Gift category provider access remains blocked by backend HTTP 403 from Phase 2.
