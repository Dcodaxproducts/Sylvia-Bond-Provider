# Handoff: Calendar API Discovery

## Scope
- User asked to inspect existing APIs and Calendar module files.
- No app code changed.

## Findings
- Calendar module currently has no repo, service, controller, or binding.
- Calendar UI uses `dummyEvents` from `lib/features/calendar/data/model/event_model.dart`.
- Local Flutter API layer only wires `GET api/v1/customer/events/upcoming`.
- Swagger exists at `https://gift.dcodax.net/docs`; JSON at `https://gift.dcodax.net/docs-json`.
- Swagger confirms full Calendar APIs exist on backend but are not wired in Flutter.

## Swagger-Confirmed Calendar APIs
- `GET /api/v1/customer/events` with `page`, `limit`, `search`, `eventType`, `fromDate`, `toDate`, `recipientId`, `sortBy`, `sortOrder`.
- `POST /api/v1/customer/events`.
- `GET /api/v1/customer/events/calendar` with `month`, `year`, `eventType`.
- `GET /api/v1/customer/events/upcoming` with `limit`, `daysAhead`, `eventType`.
- `GET /api/v1/customer/events/{id}`.
- `PATCH /api/v1/customer/events/{id}`.
- `DELETE /api/v1/customer/events/{id}`.
- `GET /api/v1/customer/events/{id}/reminder-settings`.
- `PATCH /api/v1/customer/events/{id}/reminder-settings`.
- Contact APIs also exist under `/api/v1/customer/contacts`.

## Missing In Current Flutter API Layer
- No Calendar repo/service/controller.
- No endpoint constants for full event CRUD/list/calendar/reminder settings beyond upcoming.
- No contacts/recipients API wiring in current Flutter files.
- Notification preferences endpoint exists, but it is global notification preference, not event-specific reminder settings.
