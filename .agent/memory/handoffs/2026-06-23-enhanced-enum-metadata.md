# Handoff: enhanced-enum-metadata

## Scope
- Refactored feature enum metadata to Dart enhanced enum constructor fields.
- Locked the rule with `test/features/enum_metadata_architecture_test.dart`.

## Changed Pattern
- Static values now live on enum instances:
  - `labelKey`
  - `apiValue`
  - `foregroundColor`
  - `backgroundColor`
  - `icon`
  - `isActive`
- Backend parsing now stays outside enum files. Response models/services parse dynamic strings using enum fields such as `apiValue`.

## Files Updated
- `lib/features/auth/data/enum/otp_flow.dart`
- `lib/features/items/data/enum/item_availability.dart`
- `lib/features/items/data/model/inventory_item_model.dart`
- `lib/features/offers/data/enum/offer_discount_type.dart`
- `lib/features/offers/data/enum/offer_status.dart`
- `lib/features/offers/data/model/offer_model.dart`
- `lib/features/orders/data/enum/assigned_order_status.dart`
- `lib/features/history/data/enum/history_order_status.dart`
- `lib/features/payouts/data/enum/payout_status.dart`
- `lib/features/ratings/data/enum/review_status.dart`
- `.agent/skills/flutter/SKILL.md`
- `.agent/skills/flutter/architecture.md`
- `.agent/context/registry.md`
- `.agent/memory/decisions.md`
- `.agent/memory/learning_log.md`

## Verification
- Red: `fvm flutter test test/features/enum_metadata_architecture_test.dart`
- Green after refactor:
  - `fvm flutter test test/features/enum_metadata_architecture_test.dart`
- `fvm flutter analyze`

## Follow-Up Correction
- Removed `fromBackend` / `fromIsActive` helpers from enum files after review.
- `InventoryItemModel.fromJson` and `OfferModel.fromJson` now own backend status parsing.
