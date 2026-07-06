# Handoff: payouts-production-actions

**Date:** 2026-06-29
**Scope:** Provider payouts production action slice from the provider production-readiness plan.

## Completed

- Added provider earnings endpoints to `Endpoints`: summary, chart, and ledger.
- Added focused earnings query/summary/chart/ledger models under `features/payouts/data/model/`.
- Updated `PayoutsRepo` with API-only earnings methods and primitive/map inputs.
- Updated `PayoutsServiceImpl.getPayoutData()` to start payout summary/history/methods plus earnings summary/chart/ledger reads in parallel and preserve partial success.
- Added payout preview controller state/action through `PayoutPreviewMixin`.
- Wired `RequestPayoutForm` to debounce amount changes and render backend preview amount/fee/net values.
- Added saved payout method detail route with metadata-only edit, set default, manual verify, activate/deactivate, and delete actions through `PayoutMethodActionsMixin`.
- Wired payout method tiles to `PayoutMethodDetailScreen`.
- Routed payout result `view_payout_history` to `PayoutHistoryScreen`.
- Updated payout docs, registry, decisions, learning log, active plan, and checklists.

## Verification

```bash
rm -rf build/unit_test_assets && fvm flutter test test/features/payouts/payouts_api_integration_test.dart test/features/payouts/payouts_screen_test.dart
# 16 tests passed

fvm flutter analyze
# No issues found
```

## Notes

- Bank method edit is intentionally metadata-only: `accountHolderName`, `bankName`, and `isActive`.
- Raw account/routing/account-type/country/currency edits should remain unavailable; providers should add a replacement bank method and delete/deactivate the old one.
- The next production-readiness slice is Task 5: Orders actions, checklist, timeline, and notification replacement.
