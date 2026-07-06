# Notifications API

Date: 2026-06-29

## Scope

Provider notifications now live in `lib/features/notifications` with full `data/domain/presentation` ownership. Home and Orders only route into this feature; they do not own notification data.

## Implemented Endpoints

### `GET /api/v1/notifications`

Used by `NotificationsScreen` for the shared list route.

Query params sent by `NotificationQueryModel`:

```json
{
  "page": "1",
  "limit": "10",
  "filter": "ALL",
  "type": "ORDER",
  "isRead": "false",
  "groupByDate": "true",
  "sortOrder": "DESC"
}
```

`type` and `isRead` are omitted when not selected. Current UI uses:

- Home bell: no `type`, so all notifications load.
- Orders bell: `type=ORDER`.
- Filter tabs: `ALL`, `UNREAD`, `BIRTHDAYS`, `DELIVERIES`, `NEW_CONTACTS`.

Response parsing expects a list envelope:

```json
{
  "data": [
    {
      "id": "notif-1",
      "title": "Order update",
      "message": "Order #ORD-10293 needs attention.",
      "type": "ORDER",
      "isRead": false,
      "metadata": {"orderId": "order-1"},
      "createdAt": "2026-06-29T06:00:00.000Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 10,
    "total": 1,
    "totalPages": 1
  }
}
```

Unknown notification types fall back to `NotificationType.system`.

### `GET /api/v1/notifications/summary`

Used with the list load via `Future.wait` in `NotificationsController.loadNotifications`.

Expected `data` keys:

```json
{
  "total": 12,
  "unread": 3,
  "birthdays": 1,
  "deliveries": 4,
  "newContacts": 2
}
```

If summary is unavailable, the controller keeps an empty summary and derives unread count from loaded list items.

### `PATCH /api/v1/notifications/{id}/read`

Used when tapping an unread notification tile.

On success, the controller updates the matching local notification to `isRead=true` and refreshes the local unread count.

### `PATCH /api/v1/notifications/read-all`

Used by the summary card action.

On success, all currently loaded local notifications become read and unread count becomes zero.

### `POST /api/v1/notifications/{id}/action`

Used by notification action buttons.

Request body:

```json
{"action": "VIEW_ORDER"}
```

Swagger action values:

- `SEND_GIFT`
- `REMIND_ME_LATER`
- `VIEW_ORDER`
- `VIEW_CONTACT`

Current UI exposes `VIEW_ORDER` for order notifications. Additional action-specific navigation should be added with the future target screens.

### `GET /api/v1/notifications/preferences`

Used by `NotificationPreferencesScreen` on route entry only.

Expected grouped response fields are mapped onto the existing preference toggles:

```json
{
  "orders": {"push": true, "email": true},
  "security": {"push": true, "email": true},
  "marketing": {"push": false, "email": false}
}
```

### `PATCH /api/v1/notifications/preferences`

Used by the preferences save button.

Request body is generated from current settings:

```json
{
  "orders": {"push": true, "email": true},
  "security": {"push": true, "email": true},
  "marketing": {"push": false, "email": false}
}
```

## Layer Responsibilities

- `NotificationsRepo` sends endpoint/query/body data only and returns `ApiResult<Response>`.
- `NotificationsService` parses envelopes and serializes preference/action bodies.
- `NotificationsController` owns loading, selected filter/type, list, summary, read/read-all/action, and preferences state.
- `NotificationsScreen` triggers list/summary loading when opened.
- `NotificationPreferencesScreen` triggers preference loading when opened.
- `SettingsScreen` remains a route hub only and does not load notification APIs.

## Remaining Scope

- Device-token endpoints exist in `Endpoints`, but push token registration/deletion is not wired yet.
- Notification action handling should expand once destination screens are approved for each action type.
- Pagination controls are not exposed yet; the service/controller already parse page metadata for a future load-more UI.

## Verification

Covered by:

- `test/features/notifications/notifications_api_integration_test.dart`
- `test/features/notifications/notifications_preferences_api_integration_test.dart`
- `test/features/notifications/notifications_screen_test.dart`
- `test/features/home/home_api_integration_test.dart`
- `test/features/orders/orders_screen_test.dart`
