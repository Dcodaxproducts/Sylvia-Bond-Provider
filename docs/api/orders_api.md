# Orders API Contract

Updated: 2026-06-29

The Orders feature has an API-ready layer and production UI paths for list actions,
detail status actions, reject reasons, timeline, and fulfillment checklist:

`OrdersController -> OrdersService -> OrdersRepo -> ApiClient`

The repository accepts only primitive ids or `Map` bodies/query params and returns
`ApiResult<Response>`. The service serializes request models, parses response envelopes,
and returns plain models to the controller.

## Wired Endpoints

| Method | Endpoint | Owner |
|--------|----------|-------|
| `GET` | `/api/v1/provider/orders` | Assigned order list |
| `GET` | `/api/v1/provider/orders/summary` | Today's volume and revenue cards |
| `GET` | `/api/v1/provider/orders/reject-reasons` | Reject reason options |
| `GET` | `/api/v1/provider/orders/{id}` | Order details |
| `POST` | `/api/v1/provider/orders/{id}/action` | Accept/reject/status/fulfill actions |
| `GET` | `/api/v1/provider/orders/{id}/timeline` | Detail timeline |
| `GET` | `/api/v1/provider/orders/{id}/checklist` | Fulfillment checklist |
| `PATCH` | `/api/v1/provider/orders/{id}/checklist` | Fulfillment checklist update |

History, performance analytics, revenue analytics, rating analytics, recent orders, and export
remain owned by the later History/Analytics phase.

## Query Model

`OrderQueryModel` serializes supported filters:

- `page`
- `limit`
- `status`
- `fromDate`
- `toDate`

`AssignedOrderStatus.apiValue` is used for status query serialization.

## Action Body

`OrderActionRequestModel` serializes Swagger's `ProviderOrderActionDto`.

Required:

- `action`

Optional:

- `status`
- `reason`
- `comment`
- `note`
- `carrier`
- `trackingNumber`
- `estimatedDeliveryAt`
- `dispatchAt`
- `notifyCustomer`

Current UI behavior:

- Pending order `Process` opens `OrderActionSheet`.
- Accept submits `ACCEPT`.
- Reject opens `OrderRejectReasonSheet`, loads backend reasons, then submits `REJECT`.
- Detail more/status controls submit `FULFILL` or `UPDATE_STATUS` with status/tracking fields.
- `READY_TO_FULFILL` query/detail status serializes as `READY_FOR_PICKUP` inside action bodies because Swagger uses different enum values for reads vs actions.

## Checklist Body

`OrderChecklistModel` serializes the fulfillment checklist booleans and optional custom items.
The same focused model is used for `GET` and `PATCH`. `OrderDetailsScreen` loads the checklist after
detail data resolves and toggles call:

`PATCH /api/v1/provider/orders/{id}/checklist`

## Status Mapping

Backend status strings are parsed at the JSON boundary in `AssignedOrderModel.parseStatus`, not on
the enum. Static enum metadata remains on `AssignedOrderStatus` values.

Current query/detail mapping:

- `ALL` -> `all`
- `PENDING` -> `pending`
- `ACCEPTED` -> `accepted`
- `PROCESSING` -> `processing`
- `PACKED` -> `packed`
- `READY_TO_FULFILL` / `READY_FOR_PICKUP` -> `readyToFulfill`
- `SHIPPED` -> `shipped`
- `OUT_FOR_DELIVERY` -> `outForDelivery`
- `DELIVERED` -> `delivered`
- `COMPLETED` -> `completed`
- `CANCELLED` -> `cancelled`
- `REJECTED` -> `rejected`
- `REFUND_REQUESTED` -> `refundRequested`
- `REFUND_PROCESSING` -> `refundProcessing`
- `REFUNDED` -> `refunded`
- `REFUND_REJECTED` -> `refundRejected`

The raw backend status is preserved on response models as `rawStatus`.

## Fallback Behavior

- API failure for list/summary/detail/timeline returns existing dummy design data.
- A successful empty list stays empty.
- Reject reasons, action, and checklist failures return empty/null results instead of inventing data.
- Failed order actions do not optimistically mutate the visible order status.

## Removed Dummy UI

- Orders tab no longer shows a route back button.
- Orders tab no longer renders the barcode/scanner FAB until product approves scanner or manual lookup behavior.
- Orders bell opens shared `NotificationsScreen(initialType: NotificationType.order)` instead of the legacy local dummy notification route.

## Live QA Check

Account: `shafiquecbl@gmail.com`

Verified on 2026-06-23:

- `GET /api/v1/provider/orders?limit=20` -> `success: true`, empty `data`, `meta.total: 0`
- `GET /api/v1/provider/orders/summary` -> zero counts/revenue, `currency: PKR`
- `GET /api/v1/provider/orders/reject-reasons` -> returned backend reason keys/labels

Not live-tested yet:

- detail/action/timeline/checklist endpoints, because the approved QA provider currently has no orders.
