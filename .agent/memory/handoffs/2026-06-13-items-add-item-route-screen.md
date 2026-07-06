# Handoff: Items Add Item Route Screen

Date: 2026-06-13

## Context

The P-03 design shows Inventory and Add New Item as separate phone screens. The previous implementation swapped `AddItemFormView` inside `ItemsScreen` using controller state and used a locally styled `ElevatedButton` for save.

## Changes

- Added `lib/features/items/presentation/view/add_item_screen.dart`.
- Deleted `lib/features/items/presentation/widgets/form/add_item_form_view.dart`.
- Updated `ItemsScreen` to stay as inventory-only and call `AppNav.push(const AddItemScreen())` from the add action.
- Removed add-form body-state fields/methods from `ItemsController`.
- Replaced the save `ElevatedButton` with `PrimaryButton`.
- Switched the add action to shared `PrimaryFAB`.
- Updated `HomeActionRow` to use `PrimaryOutlineButton` and `PrimaryButton` instead of local `OutlinedButton.icon`/`ElevatedButton.icon`.
- Added `buttonKey` to `PrimaryFAB` so tests and callers can target the real `FloatingActionButton`.
- Moved add-form availability toggle state into `AvailabilityCard` with `ValueNotifier`.

## Verification So Far

- Red test observed: `fvm flutter test test/features/items/items_screen_test.dart` failed because `add_item_screen.dart` was missing and the route was still an in-tab form.
- `fvm dart format --page-width 110 lib/core/widgets/primary_fab.dart lib/features/items/presentation/view/items_screen.dart lib/features/items/presentation/view/add_item_screen.dart lib/features/items/presentation/controller/items_controller.dart lib/features/items/presentation/widgets/form/availability_card.dart test/features/items/items_screen_test.dart`
- `fvm flutter analyze lib/core/widgets/primary_fab.dart lib/features/items test/features/items/items_screen_test.dart test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/items/items_screen_test.dart`
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- Red test observed: `fvm flutter test test/features/dashboard/dashboard_screen_test.dart` failed because `HomeActionRow` still used local button classes.
- `fvm flutter analyze`
- `fvm flutter test`
- `fvm flutter build apk --debug`
- `git diff --check`
- `code-review-graph build`

## Notes

Flutter still prints the existing iOS CocoaPods/Swift Package Manager migration warning before analyze/test/build commands.
