# Handoff: Payouts API

## Summary

Phase 11 provider payouts API is wired.

Implemented:

- Provider payout endpoint constants in `Endpoints`.
- Focused payout model files with `models.dart` barrel; removed `payout_models.dart`.
- `PayoutsRepoImpl(apiClient: Get.find())` for payout summary/list/preview/request/detail/cancel and payout-method list/create/detail/update/delete/default/verify.
- `PayoutsServiceImpl` parsing and request-model serialization.
- `PayoutsController` async load/request state, selected-method fallback, and idempotency-key generation outside widgets.
- `RequestPayoutForm` now waits for controller success before pushing result screen.
- Docs/checklists updated for live QA results.

## Live API Notes

Approved Gmail QA provider on 2026-06-24:

- Summary: success, USD, zero totals.
- Payout list: success, empty data.
- Payout methods: success, `primary=null`, empty methods.
- Preview with amount only: HTTP 400 because no payout method exists.

No separate provider payout chart endpoint exists in Swagger, so chart points are derived from payout history when available.

## Verification

- `fvm flutter test test/features/payouts/payouts_api_integration_test.dart`
- `fvm flutter test test/features/payouts/payouts_screen_test.dart`
- `fvm flutter analyze`
- `fvm flutter test` — 92 tests passed
