# History / Analytics API Contract

Updated: 2026-07-01

The History feature now has an API-ready layer:

`HistoryController -> HistoryService -> HistoryRepo -> ApiClient`

The repository accepts only primitive/map query params and returns `ApiResult<Response>`.
The service starts independent reads in parallel, parses response envelopes, and composes the current
`HistoryData` facade consumed by P-08 UI.

## Wired Endpoints

| Method | Endpoint | Owner |
|--------|----------|-------|
| `GET` | `/api/v1/provider/orders/history` | Order history list |
| `GET` | `/api/v1/provider/orders/performance` | Completion/revenue performance |
| `GET` | `/api/v1/provider/orders/analytics/revenue` | Revenue chart analytics |
| `GET` | `/api/v1/provider/orders/analytics/ratings` | Ratings breakdown |
| `GET` | `/api/v1/provider/orders/recent` | Recent provider orders |
| `GET` | `/api/v1/provider/orders/export` | CSV export |

## Query Models

`HistoryQueryModel` serializes order-history filters:

- `page`
- `limit`
- `status`
- `search`
- `fromDate`
- `toDate`
- `sortBy`
- `sortOrder`

`HistoryAnalyticsQueryModel` serializes analytics filters:

- `range`
- `fromDate`
- `toDate`

Live Swagger range values verified on 2026-07-01:

- Performance: `TODAY`, `THIS_WEEK`, `THIS_MONTH`, `CUSTOM`
- Revenue analytics: `DAILY`, `WEEKLY`, `MONTHLY`

`HistoryExportQueryModel` serializes export filters:

- `status`
- `fromDate`
- `toDate`
- `format`

## Live QA Response Shapes

Account: `shafiquecbl@gmail.com`

Verified on 2026-06-23:

- `GET /api/v1/provider/orders/history?limit=5` -> `success: true`, empty `data`, pagination meta total `0`
- `GET /api/v1/provider/orders/performance?range=THIS_WEEK` -> zero completion/revenue/order counts, `currency: PKR`
- `GET /api/v1/provider/orders/analytics/revenue?range=WEEKLY` -> zero `totalRevenue`, `currency: PKR`, one chart point
- `GET /api/v1/provider/orders/analytics/ratings` -> zero average/review count and distribution keys `1` through `5`
- `GET /api/v1/provider/orders/recent?limit=5` -> `success: true`, empty `data`
- `GET /api/v1/provider/orders/export?format=CSV` -> CSV header row

## Fallback / Partial Success Behavior

- History, recent orders, performance, revenue analytics, and ratings analytics are independent reads.
- Successful slices stay visible even if another slice fails.
- Missing performance/revenue/ratings slices use the existing P-08 dummy values for that slice only.
- Successful empty history/recent lists remain empty when analytics endpoints succeed.
- CSV export returns the response body on success and `null` on failure.

## UI Ownership

- `OrderHistoryPerformanceScreen` remains the order-history entry route with completion, revenue, and recent order overview.
- Order history filters are real controls: search, status, date range, and sort call `HistoryController.loadOrders()` with `HistoryQueryModel`.
- `PerformanceAnalyticsScreen` shows performance metrics and revenue chart only.
- Performance range chips call `HistoryController.loadAnalytics()` with separate performance/revenue range values.
- Ratings summary, recent-order lists, order-status tabs, no-op filters, no-op calendar actions, and read-only save buttons must not be rendered in Performance Analytics unless product explicitly re-approves a mixed analytics screen.

## Model Organization

`history_models.dart` was removed. New model files are focused under
`lib/features/history/data/model/`, with `models.dart` as the only barrel and dummy data under
`data/model/dummy/`.
