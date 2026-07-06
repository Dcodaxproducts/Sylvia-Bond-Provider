# Handoff: payout design/API refresh

Date: 2026-06-29

## Scope

Refreshed provider payout, payout-method, and earnings API truth against live Swagger and compared it with the current minimal payout UI/design.

## Findings

- `GET /api/v1/provider/payouts/summary`, `GET /api/v1/provider/payouts`, and `GET /api/v1/provider/payout-methods` are independent reads. Next implementation should use `Future.wait` or equivalent parallel orchestration while preserving partial success behavior.
- `PATCH /api/v1/provider/payout-methods/{id}` updates only display/status metadata: `accountHolderName`, `bankName`, and `isActive`.
- Saved-bank UI must not offer routing number, account number, account type, country, or currency edits. Changing real bank details means adding a replacement bank method and deleting/deactivating the old one.
- Provider earnings has separate APIs: `/api/v1/provider/earnings/summary`, `/chart`, and `/ledger`. Current chart-from-payout-history behavior is fallback only.
- Payout Figma/design is missing production actions: preview-on-change, method detail/actions, set default, verify, delete/deactivate, metadata-only edit, result history/detail routing, earnings ledger/ranges, and real empty/error states.

## Updated Files

- `docs/api/provider_design_gap_audit.md`
- `docs/api/payouts_api.md`
- `.agent/plan/checklists/payouts-api.md`
- `.agent/plan/checklists/provider-api-integration.md`
- `.agent/plan/active.md`

## Next

Create a focused implementation checklist after the revised payout design is approved. Do not start coding until the user confirms the payout action design direction.
