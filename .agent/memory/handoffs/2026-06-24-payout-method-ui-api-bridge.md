# Handoff: Payout Method UI/API Bridge

Date: 2026-06-24

## Problem

`AddPayoutMethodForm` validated and closed the route without calling any API. The payout method API layer existed, but the UI action was not wired.

## Fixed

- Added `PayoutsController.createBankAccount(BankAccountRequestModel request)`.
- Added `PayoutsController.isSavingPayoutMethod` for the submit loading state.
- Updated `AddPayoutMethodForm` to collect backend-required bank fields:
  - account holder name
  - bank name
  - account type
  - routing number
  - account number
  - country
  - currency
- Submit now calls `PayoutsController.find.createBankAccount(...)` and closes only on success.
- Card payout option remains visible but unavailable because provider Swagger does not expose a card create/connect endpoint.
- Added `PayoutBankAccountType` enhanced enum with API values.
- Added widget/controller test coverage proving the bank-account POST path.

## Verification

- `fvm flutter test test/features/payouts/payouts_api_integration_test.dart --plain-name "controller creates bank payout method through service and selects it"`
- `fvm flutter test test/features/payouts/payouts_screen_test.dart --plain-name "add payout method form submits bank account API request"`
- `fvm flutter test test/features/payouts/payouts_api_integration_test.dart`
- `fvm flutter test test/features/payouts/payouts_screen_test.dart`
- `jq empty assets/languages/en.json assets/languages/ar.json`
- `fvm flutter analyze`
- `fvm flutter test`
- `code-review-graph build`

All commands above passed before this handoff was written. Full Flutter test suite result: 108/108 passing.

## Remaining Payout Gaps

- Request payout preview still needs live `/api/v1/provider/payouts/preview` wiring.
- Bank account tokenization/security requirements need backend/product confirmation before production release.
- Card payout method support remains unavailable until backend exposes a provider card flow.
