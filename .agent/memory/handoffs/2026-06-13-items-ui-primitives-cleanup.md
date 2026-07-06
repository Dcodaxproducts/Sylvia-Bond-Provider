# Handoff: Items UI Primitives Cleanup

Date: 2026-06-13

## Context

The Items controller previously held `TextEditingController`, `GlobalKey<FormState>`, and form submit focus handling. That put Flutter UI/form primitives into a GetX feature controller.

## Changes

- Added an architecture test that fails if `ItemsController` contains `TextEditingController`, `GlobalKey<FormState>`, or `FocusManager`.
- Removed search/form controllers, form key, submit validation, and focus cleanup from `ItemsController`.
- Kept `ItemsController` to plain feature state: list/form mode, search query, selected filter, inventory data, item availability, and form availability.
- Moved search controller ownership/disposal to `ItemsSearchBar` state.
- Moved add-item form key, field controllers, validation, focus cleanup, and disposal to `AddItemFormView` state.
- Preserved const public widget constructors.

## Verification

- Red test observed: `fvm flutter test test/features/items/items_screen_test.dart` failed on `items controller does not own widget form primitives`.
- `fvm dart format --page-width 110 lib/features/items/presentation/controller/items_controller.dart lib/features/items/presentation/widgets/inventory/items_search_bar.dart lib/features/items/presentation/widgets/form/add_item_form_view.dart test/features/items/items_screen_test.dart`
- `fvm flutter analyze lib/features/items/presentation/controller/items_controller.dart lib/features/items/presentation/widgets/inventory/items_search_bar.dart lib/features/items/presentation/widgets/form/add_item_form_view.dart test/features/items/items_screen_test.dart`
- `fvm flutter test test/features/items/items_screen_test.dart`
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
- `fvm flutter analyze`
- `fvm flutter test`
- `fvm flutter build apk --debug`
- `git diff --check`
- `code-review-graph build`

## Notes

Flutter still prints the existing iOS CocoaPods/Swift Package Manager migration warning before analyze/test/build commands. Android debug build also prints the existing Kotlin Gradle Plugin future-compat warning.
