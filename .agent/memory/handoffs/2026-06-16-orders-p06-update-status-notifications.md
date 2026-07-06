# Handoff: Orders P-06 Update Status + Notifications

## Request
Continue with the next feature and include both screens from `Gift shop/🚚 P-06_ Update Order Status.png`.

## Scope Completed
- Added `OrderDetailsScreen` as a pushed route from both Process and Details actions.
- Added `OrderNotificationsScreen` as a pushed route from the Orders header notification button.
- Kept both screens under the existing `orders` feature.
- Added dummy detail and notification models through the Orders service/controller layer.
- Added status update support through `OrdersController.updateOrderStatus`.
- Added localized keys for detail, timeline, item totals, and notifications.
- Added focused widget coverage for route navigation and P-06 content.

## Verification
- `dart format --page-width 110 ...`
- `fvm flutter analyze`
- `fvm flutter test test/features/orders/orders_screen_test.dart`
- `fvm flutter test`
- `jq empty assets/languages/en.json assets/languages/ar.json`
- `git diff --check`

## Notes
- Flutter still prints the existing iOS Swift Package / CocoaPods warning before analyze/test.
- P-06 is UI-only. No backend endpoints were added.
- The current Order Details dummy totals follow the P-06 reference content, while the list order amount still follows P-05.
