# Items Screen UI

## Scope

- Built the `Gift shop/P-03_ Add & Manage Items.png` pass for the Items tab.
- Kept Dashboard as the nav shell; Items owns the inventory list and add-item form states.
- Stayed UI-only with local dummy data.

## Changes

- Added `ItemAvailability`, `InventoryItemModel`, and `ItemsData`.
- Replaced the Items placeholder with `ItemsScreen`, using `ValueNotifier` to switch between inventory and add form.
- Added organized widgets under `presentation/widgets/shared`, `inventory`, and `form`.
- Added English/Arabic localization keys for inventory, item cards, and add-item form labels.
- Updated dashboard regression expectations so the Items tab opens the real inventory screen.
- Added `test/features/items/items_screen_test.dart` for inventory-to-form behavior.

## Verification

- `fvm dart format --page-width 110` on changed Dart/test files.
- `fvm dart analyze` on changed Items/Dashboard/test files.
- `fvm flutter test test/features/items/items_screen_test.dart`
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter test`
- `fvm flutter analyze`
- `fvm flutter build apk --debug`

## Notes

- Flutter still prints the existing iOS CocoaPods/SPM migration notice and Kotlin Gradle plugin future warning. Both are non-blocking for this pass.
- Lower inventory/form assertions need `scrollUntilVisible`; do not compress cards/form sections just to make tests see every section at once.
