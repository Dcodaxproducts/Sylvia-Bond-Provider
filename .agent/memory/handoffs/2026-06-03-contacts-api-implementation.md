# Handoff: Contacts API Implementation

## Completed
- Confirmed Swagger contact APIs:
  - `GET /api/v1/customer/contacts`
  - `POST /api/v1/customer/contacts`
  - `GET /api/v1/customer/contacts/{id}`
  - `PATCH /api/v1/customer/contacts/{id}`
  - `DELETE /api/v1/customer/contacts/{id}`
- Added `SaveContactRequestModel`.
- Added `ContactRepo`, `ContactService`, `ContactController`, and `ContactBinding`.
- Registered Contacts before Calendar in `get_di.dart`.
- Replaced `dummyContacts` in `ContactsScreen` with controller/API data.
- Wired Add/Edit Contact to create/update APIs.
- Wired Contact delete to delete API.
- Switched Calendar recipient picker and Gifts recipient picker to `ContactController`.
- Removed duplicated contact API methods from Calendar repo/service/controller.
- Added `docs/api/contacts_api.md`.

## Verification
- `fvm dart analyze` passed with no issues.
- `assets/languages/en.json` and `assets/languages/ar.json` parse successfully.

## Notes
- `dummyContacts` remains in the model because other non-contact dummy flows still use it.
- `lib/features/home/presentation/widgets/home_search_bar.dart` was already modified before this work and was not touched.
