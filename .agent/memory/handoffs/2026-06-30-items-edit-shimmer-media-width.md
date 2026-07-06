# Handoff: Items Edit Shimmer And Media Width

## Summary

Fixed two production UX issues in Items:

- `EditItemScreen` now shows shimmer while item detail/category data is loading, instead of painting empty form fields before text controllers are hydrated.
- `UploadPicker` now uses full available width even when no media has been selected.

## Category Source

The item category dropdown is populated from `GET /api/v1/gift-categories/lookup` through:

`ItemsController.giftCategories -> ItemsService.getGiftCategories() -> ItemsRepo.getGiftCategories() -> Endpoints.giftCategoriesLookup`.

It is intentionally not using provider business categories.

## Verification

- Added regression tests in `test/features/items/items_screen_test.dart`.
- Added full-width picker test in `test/features/uploads/uploads_picker_test.dart`.
- Focused tests passed locally before handoff.
