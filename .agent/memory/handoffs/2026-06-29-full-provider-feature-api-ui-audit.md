# Handoff: full provider feature/API/UI audit

Date: 2026-06-29

## Scope

Deep re-audit of every active provider app feature against live Swagger, current repo layers, visible
UI actions, and local Figma/reference screens.

## Swagger Source

- `https://gift.dcodax.net/docs-json` briefly returned HTTP 502 during the audit, then returned HTTP 200 on final retry.
- `http://167.253.157.71:3000/docs-json` also returned HTTP 200.
- Both payloads matched exactly (`sha256: cb953c47858fe8c4869af4b649fe93d5c10e21d8a1fdefb7e0a9f1cf2f1441b5`).

## Main Output

- `docs/api/full_provider_feature_api_ui_audit.md`
- Updated `docs/api/provider_design_gap_audit.md` to point to the full audit.
- Updated `.agent/plan/checklists/full-provider-feature-api-ui-audit.md`.

## Key Findings

- Do not count API layer existence as UI completion. Many features have repos/services/controllers but visible screens are still local-only or incomplete.
- Items create is not in app layers yet even though Swagger has `POST /provider/inventory`; Add Item still validates and pops.
- Offers create layer exists, but Create Offer screen lacks backend-required `itemId`, `title`, and real date values, then pops locally.
- Orders action API exists, but status/action UI is too narrow; accept/reject/reject-reasons/checklist/tracking/refund flows are missing or partial.
- Ratings review response APIs are partially wired, but filters/load-more/chat are still local/no-op. Chat should be a separate `/chats` integration slice.
- Payouts need preview-on-change, saved-method actions, earnings summary/chart/ledger, and parallel initial loads.
- Settings needs dedicated Edit Profile, full Business Info editor, notification preferences, and support/contact decisions.
- Shared upload/media infrastructure is a blocker for Add Item media, profile/avatar/logo, and chat attachments.

## Recommended Implementation Order

1. Shared upload/media infrastructure.
2. Add Item create flow.
3. Create Offer real payload flow.
4. Payout production actions and earnings APIs.
5. Edit Profile and Business Info.
6. Orders action/status expansion.
7. Ratings review UX and pagination/filtering.
8. Chat API integration.
9. Notifications/preferences.
10. Replace remaining dummy/no-op controls with error/empty/unavailable states.

## Next Step

Ask the user which implementation slice to start with. Recommended first slice: shared upload/media,
because it blocks Add Item and profile/business media work.
