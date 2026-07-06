# Payouts API Contract

Last updated: 2026-06-29

Payouts are now wired through:

- `PayoutsController -> PayoutsService -> PayoutsRepo -> ApiClient`
- `PayoutsRepo` accepts primitive strings/maps only and returns `ApiResult<Response>`
- `PayoutsServiceImpl` serializes request models and parses backend envelopes into plain payout models

## Provider Payout Endpoints

| Method | Path | App Use |
| --- | --- | --- |
| `GET` | `/api/v1/provider/payouts/summary` | Payout availability/summary totals |
| `GET` | `/api/v1/provider/payouts` | Payout history list |
| `GET` | `/api/v1/provider/payouts/preview` | Fee/net preview before request |
| `POST` | `/api/v1/provider/payouts/request` | Submit payout request |
| `GET` | `/api/v1/provider/payouts/{id}` | Payout detail |
| `POST` | `/api/v1/provider/payouts/{id}/action` | Cancel payout with `action=CANCEL` |

`GET /api/v1/provider/payouts` supports `page`, `limit`, `range`, `fromDate`, `toDate`, `status`, `sortBy`, and `sortOrder`.
Valid payout history statuses are `ALL`, `PENDING`, `PROCESSING`, `COMPLETED`, `FAILED`, and
`CANCELLED`. Valid ranges are `ALL_TIME`, `LAST_30_DAYS`, `LAST_90_DAYS`, and `CUSTOM`.

`POST /api/v1/provider/payouts/request` requires:

```json
{
  "amount": 1250,
  "payoutMethodId": "method-1",
  "idempotencyKey": "provider_payout_..."
}
```

## Provider Payout Method Endpoints

| Method | Path | App Use |
| --- | --- | --- |
| `GET` | `/api/v1/provider/payout-methods` | Saved payout methods |
| `POST` | `/api/v1/provider/payout-methods/bank-accounts` | Create bank account method |
| `GET` | `/api/v1/provider/payout-methods/{id}` | Method detail |
| `PATCH` | `/api/v1/provider/payout-methods/{id}` | Update method labels/status |
| `DELETE` | `/api/v1/provider/payout-methods/{id}` | Remove method |
| `PATCH` | `/api/v1/provider/payout-methods/{id}/default` | Set default method |
| `POST` | `/api/v1/provider/payout-methods/{id}/verify` | Verify method |

Bank account create requires `accountHolderName`, `bankName`, `accountType`, `country`, and `currency`. Optional fields include `routingNumber`, `accountNumber`, `iban`, and `isDefault`.

`PATCH /api/v1/provider/payout-methods/{id}` updates display/status metadata only:

```json
{
  "accountHolderName": "Sylvia Bond",
  "bankName": "Chase Bank Personal",
  "isActive": true
}
```

It does not update `routingNumber`, `accountNumber`, `iban`, `accountType`, `country`, or
`currency`. If the provider needs to change actual bank details, the app should guide them to add
a new bank account and delete/deactivate the old payout method.

`POST /api/v1/provider/payout-methods/{id}/verify` accepts `verificationMethod` values
`STRIPE_CONNECT`, `PLAID`, and `MANUAL`, with optional `publicToken` for tokenized flows.

`AddPayoutMethodScreen` is UI-wired for the bank-account create path. The visible form collects account holder, bank name, account type, routing number, account number, country, and currency, then submits through `PayoutsController.createBankAccount`. Card payout methods remain unavailable because the current provider Swagger does not expose a provider card-create/connect flow.

## Provider Earnings Endpoints

Live Swagger exposes provider earnings separately from payouts:

| Method | Path | App Use |
| --- | --- | --- |
| `GET` | `/api/v1/provider/earnings/summary` | Earnings totals by range |
| `GET` | `/api/v1/provider/earnings/chart` | Earnings chart by period |
| `GET` | `/api/v1/provider/earnings/ledger` | Earnings ledger rows |

Earnings summary and ledger ranges are `LAST_7_DAYS`, `LAST_30_DAYS`, `LAST_90_DAYS`,
`ALL_TIME`, and `CUSTOM`. Earnings chart periods are `DAILY`, `WEEKLY`, and `MONTHLY`.
Ledger supports `type=ALL|ORDER_EARNING|REFUND_DEDUCTION|PENALTY|PAYOUT|ADJUSTMENT` and
`status=ALL|PENDING|AVAILABLE|PAID|FAILED`.

The app now calls these earnings endpoints as part of the payout initial load. Earnings summary
updates the total earnings metric, earnings chart replaces the old payout-history-derived chart when
backend chart data is available, and earnings ledger is parsed into `PayoutData.earningsLedger` for
future ledger UI expansion.

## Loading Strategy

`PayoutsServiceImpl.getPayoutData()` starts these reads in parallel:

- `GET /api/v1/provider/payouts/summary`
- `GET /api/v1/provider/payouts`
- `GET /api/v1/provider/payout-methods`
- `GET /api/v1/provider/earnings/summary`
- `GET /api/v1/provider/earnings/chart`
- `GET /api/v1/provider/earnings/ledger`

Partial success is preserved: if one call fails, successful summary/history/method/earnings responses
still update the screen instead of discarding all data.

## Current UI Gaps

- `RequestPayoutScreen` now calls payout preview after amount changes and renders backend fee/net
  values.
- `PayoutMethodsScreen` now opens `PayoutMethodDetailScreen`, which supports set default, manual
  verify, metadata-only activate/deactivate, and delete actions.
- `PayoutResultCard.view_payout_history` now routes to `PayoutHistoryScreen`.
- Bank-account edit UI must be metadata-only. Raw bank-detail changes require creating a replacement
  bank method.

## Mapping Notes

- Local payout statuses are `all`, `completed`, `pending`, and `failed`.
- Backend `PROCESSING` maps to local `pending`.
- Backend `CANCELLED`/unknown terminal values map to local `failed` for current UI badges.
- Live Swagger exposes `/api/v1/provider/earnings/summary`, `/api/v1/provider/earnings/chart`, and `/api/v1/provider/earnings/ledger`; the app now consumes them during payout initial load.
- Successful empty payout lists/method lists are preserved as empty. Dummy data is used only when API calls fail.

## Live QA Results

Executed with approved Gmail QA provider on 2026-06-24:

| Endpoint | Result |
| --- | --- |
| `GET /api/v1/provider/payouts/summary` | `success=true`, `currency="USD"`, all totals zero |
| `GET /api/v1/provider/payouts?limit=5` | `success=true`, empty `data`, pagination total `0` |
| `GET /api/v1/provider/payout-methods` | `success=true`, `primary=null`, empty `methods` |
| `GET /api/v1/provider/payouts/preview?amount=1250` | HTTP 400 because the QA provider has no payout method yet |

## Tests

- `test/features/payouts/payouts_api_integration_test.dart`
- `test/features/payouts/payouts_screen_test.dart`

Coverage includes widget tests proving Add Payout Method submits `POST /api/v1/provider/payout-methods/bank-accounts`, Request Payout loads preview data, saved payout method actions call the backend, and payout result history opens the history route.
