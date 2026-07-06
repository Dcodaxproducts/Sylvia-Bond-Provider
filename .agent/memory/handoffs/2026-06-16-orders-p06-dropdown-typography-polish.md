# Handoff: Orders P-06 Dropdown + Typography Polish

## Request
Fix the Manage Fulfillment dropdown background/menu color and reduce P-06 font weights where the design looked too bold.

## Changes
- `OrderFulfillmentCard` now sets a light field fill (`#F8FAFC`) and explicit `dropdownColor: context.theme.cardColor`.
- Dropdown selected/menu text now uses regular weight.
- Order detail summary, customer name, timeline labels, item titles, totals, notification titles, and status badge weights were reduced.
- Added regression coverage in `orders_screen_test.dart` for dropdown surfaces and representative font weights.

## Verification
- `dart format --page-width 110 ...`
- `fvm flutter analyze`
- `fvm flutter test test/features/orders/orders_screen_test.dart`

## Notes
- Root cause for the dark dropdown was the dropdown popup relying on inherited/default menu surface instead of an explicit local menu surface.
- Flutter still prints the existing iOS Swift Package / CocoaPods warning before analyze/test.
