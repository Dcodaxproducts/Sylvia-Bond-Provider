# Session Handoff - 2026-06-30 API Seed and Route App Bars

## What was done
- Seeded real backend data for the approved Gmail QA provider instead of adding local dummy rows.
- Created inventory item `cmr0mcfld000v2f4bu9j43tjy` through `POST /api/v1/provider/inventory`.
- Created offer `cmr0mchtd000x2f4blcsheqh2` through `POST /api/v1/provider/offers`.
- Added `AppRouteAppBar` and moved pushed route headers into `Scaffold.appBar` for Items, Offers, History, Payout, and Ratings routes.
- Added a UI contract test to prevent route headers inside scroll bodies and to keep chips text-only.
- Removed visible chip check icons from remaining `ChoiceChip` usage.
- Fixed payout narrow-width overflows in `EarningsBalanceCard` and `RequestPayoutForm`.

## What remains
- Continue replacing controller dummy fallback data with true empty/loading states where API-backed screens still seed from dummy models.
- Continue feature-by-feature review of pushed routes that still use custom header rows instead of `Scaffold.appBar`.

## Blockers
- None.

## Files touched
- `docs/api/provider_test_account.md`
- `lib/core/widgets/app_route_header.dart`
- `lib/features/items/presentation/view/add_item_screen.dart`
- `lib/features/items/presentation/view/edit_item_screen.dart`
- `lib/features/offers/presentation/view/create_offer_screen.dart`
- `lib/features/offers/presentation/view/offer_detail_screen.dart`
- `lib/features/history/presentation/view/order_history_performance_screen.dart`
- `lib/features/history/presentation/view/performance_analytics_screen.dart`
- `lib/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart`
- `lib/features/payouts/presentation/widgets/earnings/earnings_balance_card.dart`
- `lib/features/payouts/presentation/widgets/forms/request_payout_form.dart`
- `lib/features/ratings/presentation/widgets/shared/ratings_route_scaffold.dart`
- `test/core/ui_contract_test.dart`
- `test/features/offers/offers_screen_test.dart`
- `test/features/payouts/payouts_screen_test.dart`
- `test/features/ratings/ratings_chat_screen_test.dart`

## Key context
- Do not write bearer tokens to docs.
- Route-level headers should be stable `Scaffold.appBar` content; only the body should scroll.
- Phone-width tests should use a real 375x812 test surface when checking visual overflow.
- Verification passed: focused feature tests, `fvm flutter analyze`, `git diff --check`, and `code-review-graph build`.
