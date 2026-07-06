# Handoff: Offers API

## Status

Completed provider Offers API layer:

- Split `offer_models.dart` into focused model files and removed the catch-all file.
- Added `models.dart` barrel only.
- Added `OfferModel`, `OfferListModel`, `OfferQueryModel`, and `OfferRequestModel`.
- Moved fallback offer data to `data/model/dummy/offers_data.dart`.
- Added provider offers endpoint constant.
- Wired `OffersRepo` to:
  - `GET /api/v1/provider/offers`
  - `POST /api/v1/provider/offers`
  - `GET /api/v1/provider/offers/{id}`
  - `PATCH /api/v1/provider/offers/{id}`
  - `DELETE /api/v1/provider/offers/{id}`
- Updated `OffersService` to parse envelopes and serialize `OfferRequestModel` before repo calls.
- Updated `OffersController` to own loading, loaded offers, selected detail, and create/update/delete use cases.
- Kept `CreateOfferScreen` local-only because the UI still cannot provide required `itemId`, `title`, and `startDate` fields.

## Live Check

Executed against approved Gmail QA provider on 2026-06-23:

```bash
GET /api/v1/provider/offers?limit=20
```

Result:

```json
{
  "success": true,
  "message": "Promotional offers fetched successfully",
  "dataLength": 0,
  "meta": {"page": 1, "limit": 20, "total": 0, "totalPages": 0}
}
```

## Verification

Passed:

```bash
fvm flutter test test/features/offers/offers_architecture_test.dart test/features/offers/offers_api_integration_test.dart
fvm flutter test test/features/offers/offers_screen_test.dart
fvm flutter test test/features/dashboard/dashboard_screen_test.dart
fvm flutter analyze
```

## Next

Make Create Offer route practical for API submit:

- Use inventory lookup for real item selection.
- Add/own a title field.
- Make start/end date fields hold real values.
- Then call `OffersController.createOffer`.
