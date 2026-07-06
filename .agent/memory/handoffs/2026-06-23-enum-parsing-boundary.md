# Handoff: enum-parsing-boundary

## Scope
- Removed backend/conversion helpers from feature enum files.
- Kept enum files as metadata-only enhanced enums.
- Moved backend status parsing to response models that already own JSON interpretation.

## Files Updated
- `test/features/enum_metadata_architecture_test.dart`
- `lib/features/items/data/enum/item_availability.dart`
- `lib/features/items/data/model/inventory_item_model.dart`
- `lib/features/items/presentation/controller/items_controller.dart`
- `lib/features/offers/data/enum/offer_discount_type.dart`
- `lib/features/offers/data/enum/offer_status.dart`
- `lib/features/offers/data/model/offer_model.dart`
- `test/features/items/items_screen_test.dart`
- `test/features/items/items_api_integration_test.dart`
- `.agent/skills/flutter/architecture.md`
- `.agent/memory/decisions.md`
- `.agent/memory/learning_log.md`

## Correct Pattern
- Enum files define const values and final fields only.
- Models/services parse backend strings with `Enum.values` and enum fields such as `apiValue`.
- Simple boolean conversion can be done directly at the call site when it is not a backend JSON boundary.

## Verification To Run
- `fvm dart format --page-width 110 ...`
- `fvm flutter test test/features/enum_metadata_architecture_test.dart`
- `fvm flutter analyze`
- `fvm flutter test`
