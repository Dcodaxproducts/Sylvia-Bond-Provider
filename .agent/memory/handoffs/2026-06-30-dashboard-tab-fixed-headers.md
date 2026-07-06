# Session Handoff - 2026-06-30 Dashboard Tab Fixed Headers

## What was done
- Fixed dashboard bottom-nav tabs so their top header/title areas no longer scroll with body content.
- Removed `SafeArea` ownership from `DashboardScreen`; tab screens now own their own fixed app bars.
- Added shared `AppTabAppBar` for bottom-nav tab headers.
- Moved fixed headers into app bars for Home, Items, Orders, Offers, and Settings.
- Moved Order Details header into `AppRouteAppBar` too because it had the same scroll-body header mistake.
- Added a UI contract test for dashboard tab headers so they cannot drift back into scroll bodies.
- Fixed mobile-width overflows exposed by the new 375x812 tests:
  - `PrimaryButton`/`PrimaryOutlineButton` text now ellipsizes inside constrained buttons.
  - Order fulfillment dropdown uses `isExpanded` and single-line ellipsis.

## What remains
- Auth login screen still has separate mobile overflow issues when tested at 375x812; not changed in this task because the user reported dashboard-tab headers.

## Blockers
- None.

## Files touched
- `lib/core/widgets/app_route_header.dart`
- `lib/core/widgets/primary_button.dart`
- `lib/features/dashboard/presentation/view/dashboard_screen.dart`
- `lib/features/home/presentation/view/home_screen.dart`
- `lib/features/items/presentation/view/items_screen.dart`
- `lib/features/items/presentation/widgets/inventory/items_inventory_view.dart`
- `lib/features/orders/presentation/view/orders_screen.dart`
- `lib/features/orders/presentation/view/order_details_screen.dart`
- `lib/features/orders/presentation/widgets/assigned_orders_list_view.dart`
- `lib/features/orders/presentation/widgets/details/order_fulfillment_card.dart`
- `lib/features/offers/presentation/view/offers_screen.dart`
- `lib/features/offers/presentation/widgets/list/offers_list_view.dart`
- `lib/features/settings/presentation/view/settings_screen.dart`
- `lib/features/settings/presentation/widgets/hub/settings_tab_header.dart`
- `test/core/ui_contract_test.dart`
- `test/features/dashboard/dashboard_screen_test.dart`
- `test/features/orders/orders_screen_test.dart`
- `test/features/settings/settings_screen_test.dart`

## Key context
- The correct pattern is: Dashboard shell owns `bottomNavigationBar`; tab screens own fixed app bars; tab scroll views contain only content below the fixed header.
- Verification passed: affected feature widget suite, `fvm flutter analyze`, `git diff --check`, and `code-review-graph build`.
