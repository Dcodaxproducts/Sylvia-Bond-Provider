# Handoff: Items Create/Edit Production Flow

## Summary

Task 7 moved Items create/edit from local UI behavior to backend-backed inventory actions.

## Completed

- Added focused item request/category models:
  - `create_item_request_model.dart`
  - `update_item_request_model.dart`
  - `item_category_model.dart`
- Added gift category lookup through Items repo/service/controller using `Endpoints.giftCategoriesLookup`.
- Added inventory create through `POST /api/v1/provider/inventory`.
- Added edit route using item detail/update/delete paths.
- Replaced dummy media tiles with shared `UploadPicker` using `UploadFolder.providerItemImages`.
- Removed Add Item stock field from submit flow because Swagger create/update does not support `stock` or `stockLimit`.
- Wired inventory card tap to `EditItemScreen`.
- Removed the route back button from the Items tab body; pushed Add/Edit screens still use route headers.
- Added `docs/api/items_api.md`.

## Verification

- `fvm flutter test test/features/items/items_api_integration_test.dart test/features/items/items_screen_test.dart test/features/items/items_architecture_test.dart test/features/uploads/uploads_picker_test.dart` passed.
- `fvm flutter analyze` passed.

## Remaining

- Run `code-review-graph build` after final verification.
- Task 8: Offers create/edit production flow.
