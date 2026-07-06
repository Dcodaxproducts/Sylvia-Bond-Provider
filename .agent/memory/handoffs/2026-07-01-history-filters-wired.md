# Handoff: History Filters Wired

## Scope

- Completed the next Task 11 slice after history/performance cleanup.
- Added backend-backed order-history filters:
  - status
  - search
  - date range
  - sort
- Added performance analytics range chips with separate backend mappings:
  - `TODAY` + `DAILY`
  - `THIS_WEEK` + `WEEKLY`
  - `THIS_MONTH` + `MONTHLY`
- Removed the old local-only order filtering expectation from tests.
- Stopped the history order section's `View All` from opening Performance Analytics.

## API Research

Live Swagger verified on 2026-07-01:

- `GET /api/v1/provider/orders/history`
  - `status`, `search`, `fromDate`, `toDate`, `sortBy`, `sortOrder`
  - `sortBy`: `createdAt`, `amount`, `status`
  - `sortOrder`: `ASC`, `DESC`
- `GET /api/v1/provider/orders/performance`
  - `range`: `TODAY`, `THIS_WEEK`, `THIS_MONTH`, `CUSTOM`
- `GET /api/v1/provider/orders/analytics/revenue`
  - `range`: `DAILY`, `WEEKLY`, `MONTHLY`

## Key Files

- `lib/features/history/data/enum/history_analytics_range.dart`
- `lib/features/history/data/enum/history_sort_option.dart`
- `lib/features/history/presentation/controller/history_controller.dart`
- `lib/features/history/domain/service/history_service.dart`
- `lib/features/history/domain/service/history_service_impl.dart`
- `lib/features/history/presentation/widgets/filters/history_order_filters.dart`
- `lib/features/history/presentation/widgets/filters/history_analytics_range_tabs.dart`
- `test/features/history/history_api_integration_test.dart`
- `test/features/history/history_screen_test.dart`

## Verification

- `fvm flutter test test/features/history/history_api_integration_test.dart test/features/history/history_screen_test.dart` passed `9/9`.
- `fvm flutter analyze` passed with no issues.

## Next

- Continue Task 11 with Refund Requests feature:
  - `GET /api/v1/provider/refund-requests`
  - `GET /api/v1/provider/refund-requests/summary`
  - `GET /api/v1/provider/refund-requests/reject-reasons`
  - `GET /api/v1/provider/refund-requests/{id}`
  - `POST /api/v1/provider/refund-requests/{id}/action`
