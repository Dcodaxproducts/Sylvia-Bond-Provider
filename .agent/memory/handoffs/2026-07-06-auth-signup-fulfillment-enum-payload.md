# Handoff: Auth Signup Fulfillment Enum Payload

## Context
- QA reported provider signup step 3 failed with backend validation: `each value in fulfillmentMethods must be...`.
- Screenshot showed `Both Methods` selected on `Fulfillment Setup`.

## Root Cause
- `SignupFormState._fulfillmentMethods` serialized UI-ish lowercase values:
  - `pickup`
  - `delivery`
- Backend expects enum values already documented and used by Business Info:
  - `PICKUP`
  - `DELIVERY`

## Changes
- Updated `lib/features/auth/presentation/widgets/signup/signup_form_state.dart`.
- Added regression assertion in `test/features/auth/provider_auth_flow_test.dart`:
  - selecting `both_methods` submits `['PICKUP', 'DELIVERY']`.

## Verification
- RED before fix:
  - `Actual: ['pickup', 'delivery']`
- GREEN after fix:
  - `fvm flutter test test/features/auth/provider_auth_flow_test.dart --plain-name "provider sign up follows three step wizard"`
