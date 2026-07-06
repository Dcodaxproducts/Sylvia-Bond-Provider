# Calendar API

Source: `https://gift.dcodax.net/docs-json`

## Events

### `GET /api/v1/customer/events`
Query: `page`, `limit`, `search`, `eventType`, `fromDate`, `toDate`, `recipientId`, `sortBy`, `sortOrder`.

### `POST /api/v1/customer/events`
Body:

```json
{
  "eventType": "BIRTHDAY",
  "title": "Sarah's Birthday",
  "recipientId": "contact-id",
  "eventDate": "2026-10-22T00:00:00.000",
  "reminderTiming": "ON_THE_DAY",
  "reminderFrequency": "ONE_TIME",
  "customAlertTime": "09:00",
  "channels": ["EMAIL", "SMS"],
  "notes": "Optional note",
  "isActive": true
}
```

`eventType`: `BIRTHDAY`, `ANNIVERSARY`, `HOLIDAY`, `WORK_MILESTONE`, `CUSTOM`.

### `GET /api/v1/customer/events/calendar`
Query: `month`, `year`, `eventType`.

### `GET /api/v1/customer/events/{id}`

### `PATCH /api/v1/customer/events/{id}`
Body matches `POST /api/v1/customer/events`; fields are optional.

### `DELETE /api/v1/customer/events/{id}`

## Reminder Settings

### `GET /api/v1/customer/events/{id}/reminder-settings`

### `PATCH /api/v1/customer/events/{id}/reminder-settings`
Body:

```json
{
  "reminderFrequency": "ONE_TIME",
  "reminderTiming": "ON_THE_DAY",
  "customAlertTime": "09:00",
  "channels": ["EMAIL", "SMS"]
}
```

`reminderFrequency`: `ONE_TIME`, `MONTHLY`, `YEARLY`.

`reminderTiming`: `ONE_DAY_BEFORE`, `THREE_DAYS_BEFORE`, `ONE_WEEK_BEFORE`, `ON_THE_DAY`, `CUSTOM`.

## Contacts

### `GET /api/v1/customer/contacts`
Query: `page`, `limit`, `search`, `relationship`, `sortBy`, `sortOrder`.
