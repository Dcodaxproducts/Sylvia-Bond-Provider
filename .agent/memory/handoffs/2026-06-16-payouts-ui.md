# Handoff: Payouts UI

## Scope

- Built `features/payouts` as a dummy-data-first provider feature.
- Wired Settings `earnings` to `EarningsScreen`.
- Wired Settings `payout_methods` to `PayoutMethodsScreen`.
- Added route screens for add method, request payout, payout requested result, and payout history.

## Architecture

- Controller has plain state only: selected method, history filter, dummy data, last requested amount.
- Form primitives stay in widgets:
  - `AddPayoutMethodForm`
  - `RequestPayoutForm`
- Repo/service/binding are present even without backend.

## Verification

Run before handing off:

```bash
dart format --page-width 110 <changed dart files>
jq empty assets/languages/en.json assets/languages/ar.json
fvm flutter analyze
fvm flutter test test/features/payouts/payouts_screen_test.dart
fvm flutter test
code-review-graph build
```
