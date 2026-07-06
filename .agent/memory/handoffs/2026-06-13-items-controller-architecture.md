# Handoff: Items Controller Architecture

Date: 2026-06-13

## Context

The Items feature had practical Flutter controls, but it still owned UI state locally and passed callbacks down through widget constructors. The user clarified that feature widgets should read the GetX controller internally so those widgets can stay const and the feature follows the `.agent` Flutter architecture rules.

## Changes

- Added `ItemsController extends GetxController implements GetxService`.
- Added `ItemsBinding` and registered it in `core/helper/get_di.dart`.
- Moved list/form mode, search/filter state, inventory availability, form controllers, and form submit validation into `ItemsController`.
- Refactored `ItemsScreen`, `ItemsInventoryView`, `ItemsSearchBar`, `ItemsFilterTabs`, `AddItemFormView`, and `AvailabilityCard` to use `GetBuilder<ItemsController>` or `ItemsController.find` internally.
- Removed Items widget callback prop drilling for search, filters, availability, and form navigation.
- Updated Items and Dashboard tests to register/use `ItemsBinding`.

## Verification

- `fvm dart format --page-width 110 ...`
- `fvm flutter analyze lib/features/items lib/core/helper/get_di.dart test/features/items/items_screen_test.dart test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/items/items_screen_test.dart`
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter test`
- `fvm flutter build apk --debug`
- `git diff --check`
- `code-review-graph build`

## Notes

Flutter still prints the global iOS Swift Package Manager/CocoaPods migration warning before analyze/test commands. The scoped Dart analysis and tests passed despite that warning.
