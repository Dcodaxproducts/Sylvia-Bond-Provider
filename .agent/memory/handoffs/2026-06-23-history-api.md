# Handoff: History API

Date: 2026-06-23

## Completed

- Wired History/Analytics API layer with correct flow:
  `HistoryController -> HistoryService -> HistoryRepo -> ApiClient`.
- Added provider history/analytics endpoint constants:
  - `GET /api/v1/provider/orders/history`
  - `GET /api/v1/provider/orders/performance`
  - `GET /api/v1/provider/orders/analytics/revenue`
  - `GET /api/v1/provider/orders/analytics/ratings`
  - `GET /api/v1/provider/orders/recent`
  - `GET /api/v1/provider/orders/export`
- Split `history_models.dart` into focused model files and deleted the catch-all file.
- Added `HistoryQueryModel`, `HistoryAnalyticsQueryModel`, `HistoryExportQueryModel`,
  `HistoryPerformanceModel`, `HistoryRevenueModel`, `HistoryRatingsModel`, `HistoryListModel`,
  and focused chart/order/rating/data models.
- Kept `HistoryData` as the UI facade so P-08 widgets did not need structural churn.
- Moved dummy fallback data to `lib/features/history/data/model/dummy/history_data.dart`.
- Updated `HistoryController` with loading state and export CSV state.
- Added `test/features/history/history_api_integration_test.dart`.
- Updated History docs, provider API checklist, registry, decisions, learning log, and provider QA notes.

## Live QA

Using approved provider `shafiquecbl@gmail.com`:

- History list returned success with empty data and pagination total `0`.
- Performance returned zero completion/revenue/order counts in `PKR`.
- Revenue analytics returned zero total revenue and one zero-value chart point.
- Ratings analytics returned zero average/review count and distribution keys `1` through `5`.
- Recent orders returned success with empty data.
- Export returned the CSV header row.

## Verification

- `fvm flutter test test/features/history/history_api_integration_test.dart` passed.
- `fvm flutter test test/features/history/history_screen_test.dart` passed.
- `fvm flutter analyze` passed with no issues before docs handoff updates.

## Next

- Continue with Phase 10 Settings / Business Info API.
- Keep provider business approval/status/admin-only fields read-only.
