# Handoff: Items Inventory API

## Status

Completed Items inventory API first pass:

- Split `item_models.dart` into focused model files and deleted the catch-all file.
- Added `models.dart` barrel only.
- Added inventory list/query/stats/item models.
- Moved dummy fallback data to `data/model/dummy/items_data.dart`.
- Wired `ItemsRepo` to provider inventory endpoints:
  - `GET /api/v1/provider/inventory`
  - `GET /api/v1/provider/inventory/stats`
  - `PATCH /api/v1/provider/inventory/{id}`
- Updated `ItemsService` to parse API envelopes and return plain models only.
- Updated `ItemsController` to own loading, stats, loaded items, search/filter state, and availability updates.
- Updated inventory cards to use stable item ids for status updates and optional backend image URLs.
- Kept `AddItemScreen` local-only because backend create DTO does not include the UI stock field.

## Verification

Passed:

```bash
fvm flutter analyze
fvm flutter test test/features/items/items_architecture_test.dart test/features/items/items_api_integration_test.dart test/features/items/items_screen_test.dart test/features/dashboard/dashboard_screen_test.dart test/features/home/home_api_integration_test.dart test/features/home/home_architecture_test.dart
fvm flutter test
```

## Notes For Next Pass

- Next likely API slice: inventory lookup/detail/create/delete, but create needs a decision on stock and category selection first.
- Swagger create body requires `name`, `price`, and `categoryId`; optional fields are description, shortDescription, currency, imageUrls, and variants.
- Live approved provider account currently has empty inventory/stats, so failure fallback still shows dummy data only when API fails; successful empty inventory remains empty.
