# Handoff: History Performance Cleanup

## Scope

- Completed the first Task 11 history/performance slice.
- Cleaned `PerformanceAnalyticsScreen` so it now shows performance metrics and revenue chart only.
- Removed unrelated Performance UI:
  - ratings summary
  - read-only `save_changes`
  - recent orders
  - order status filter tabs
  - no-op filter button
  - no-op calendar action
- Updated `HistoryServiceImpl.getHistoryData()` to start independent history/recent/performance/revenue/ratings reads in parallel.
- Added partial-success composition with `HistoryData.fromPartialApi()` so one failed analytics endpoint does not replace successful slices with all dummy data.
- Made `AnalyticsWeeklyRevenueCard` use `HistoryData.analyticsRevenue` and `analyticsRevenueDelta` instead of hardcoded values.
- Fixed mobile overflow in the analytics bar chart and locked history widget tests to 375x812.

## API Research

Confirmed from live Swagger on 2026-07-01:

- `GET /api/v1/provider/orders/history`
- `GET /api/v1/provider/orders/performance`
- `GET /api/v1/provider/orders/analytics/revenue`
- `GET /api/v1/provider/orders/analytics/ratings`
- `GET /api/v1/provider/orders/recent`
- `GET /api/v1/provider/orders/export`
- `GET /api/v1/provider/refund-requests`
- `GET /api/v1/provider/refund-requests/summary`
- `GET /api/v1/provider/refund-requests/reject-reasons`
- `GET /api/v1/provider/refund-requests/{id}`
- `POST /api/v1/provider/refund-requests/{id}/action`

## Verification

- Red check before implementation:
  - `fvm flutter test test/features/history/history_screen_test.dart test/features/history/history_api_integration_test.dart` failed because only `history` request had started and `PerformanceAnalyticsScreen` still rendered `ratings_summary`.
- Green check after implementation:
  - `fvm flutter test test/features/history/history_screen_test.dart test/features/history/history_api_integration_test.dart` passed `9/9`.

## Remaining Task 11 Work

- Wire order-history date/status/search/sort filters and performance range filters separately.
- Add Refund Requests feature with list/detail/action/reject-reasons.
