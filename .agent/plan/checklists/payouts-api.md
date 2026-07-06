# Checklist: payouts-api

> **Status:** Complete; follow-up gaps resolved by payouts production actions
> **Scope:** Provider payouts and payout methods API integration
> **Architecture:** Controller -> Service -> Repository -> ApiClient
> **Repo rule:** primitive/map input only, `ApiResult<Response>` output only

---

### API Research ✅

- [x] Refreshed Swagger from `https://gift.dcodax.net/docs-json`.
- [x] Confirmed provider payout endpoints:
  - `GET /api/v1/provider/payouts/summary`
  - `GET /api/v1/provider/payouts`
  - `GET /api/v1/provider/payouts/preview`
  - `POST /api/v1/provider/payouts/request`
  - `GET /api/v1/provider/payouts/{id}`
  - `POST /api/v1/provider/payouts/{id}/action`
- [x] Confirmed provider payout method endpoints:
  - `GET /api/v1/provider/payout-methods`
  - `POST /api/v1/provider/payout-methods/bank-accounts`
  - `GET/PATCH/DELETE /api/v1/provider/payout-methods/{id}`
  - `PATCH /api/v1/provider/payout-methods/{id}/default`
  - `POST /api/v1/provider/payout-methods/{id}/verify`
- [x] Live-checked safe GET endpoints with approved Gmail QA provider:
  - summary returned zero totals with `currency="USD"`
  - payout list returned empty `data`
  - payout methods returned `primary=null`, empty `methods`
  - preview returned HTTP 400 because the QA provider has no payout method
- [x] Refreshed again on 2026-06-29 and corrected stale earnings assumption:
  - `GET /api/v1/provider/earnings/summary`
  - `GET /api/v1/provider/earnings/chart`
  - `GET /api/v1/provider/earnings/ledger`

---

### Tests ✅

- [x] Add `test/features/payouts/payouts_api_integration_test.dart`.
- [x] Lock repo endpoint calls and primitive/map-only bodies.
- [x] Lock service response parsing for summary, history, methods, preview, request, detail, cancel, method CRUD/default/verify.
- [x] Lock controller loading, selected method, payout request idempotency, and local state mutation after service success.
- [x] Lock focused payout model files and reject `payout_models.dart`.

---

### Implementation ✅

- [x] Add provider payout endpoint constants to `Endpoints`.
- [x] Split `payout_models.dart` into focused files with `models.dart` barrel.
- [x] Add request/query models:
  - payout history query
  - payout preview query
  - payout request body
  - payout action body
  - bank account create body
  - payout method update body
  - payout method verify body
- [x] Add API contract to `PayoutsRepo` and `PayoutsRepoImpl(apiClient: Get.find())`.
- [x] Update `PayoutsServiceImpl` to parse live envelopes and serialize request models before repo calls.
- [x] Update `PayoutsController` with async load/request state and idempotency key generation outside widgets.
- [x] Keep bank-account UI submit local-only until the form has required DTO fields (`bankName`, `accountType`, `country`, `currency`).
- [x] Make payout screens safe when backend returns no payout methods or no history.
- [x] Bank-account create is now UI-wired through `AddPayoutMethodScreen`.

---

### ~~Follow-Up Design/API Gaps~~ ✅

- [x] `PayoutsServiceImpl.getPayoutData` now uses independent payout/earnings reads with partial success behavior. See `payouts-production-actions.md`.
- [x] `RequestPayoutScreen` calls `/api/v1/provider/payouts/preview` after amount/method changes and renders backend fee/net totals.
- [x] `PayoutMethodsScreen` has saved-method detail/action design for:
  - metadata-only edit: `accountHolderName`, `bankName`, `isActive`
  - set default: `PATCH /provider/payout-methods/{id}/default`
  - delete/deactivate: `DELETE /provider/payout-methods/{id}` or metadata update
  - verify: `POST /provider/payout-methods/{id}/verify`
- [x] Saved-bank edit UI does not expose routing/account-number/account-type/country/currency editing because Swagger does not allow updating those fields.
- [x] `PayoutResultCard.view_payout_history` routes to payout history instead of only `AppNav.back`.
- [x] Earnings uses `/provider/earnings/summary`, `/chart`, and `/ledger`; chart-from-payout-history fallback is removed from production behavior.

---

### Verification ✅

- [x] `fvm flutter test test/features/payouts/payouts_api_integration_test.dart`
- [x] `fvm flutter test test/features/payouts/payouts_screen_test.dart`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test`
