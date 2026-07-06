# 2026-07-01 — Dashboard Bottom Nav Inset

## Scope
- Fixed bottom-nav overlap across dashboard destinations.
- Kept `DashboardScreen` as the owner of `Scaffold.bottomNavigationBar` and `extendBody`.
- Kept Inventory add action in `Scaffold.floatingActionButton`; no Stack/manual overlay.

## Changes
- Added `DashboardBottomNavMetrics` for nav height, capped bottom margin, tab content bottom padding, and FAB bottom padding.
- Replaced tab magic bottom spacers in Home, Items, Orders, Offers, Settings, and their initial loading shimmers.
- Added bottom padding around the Inventory FAB so it clears the floating dashboard nav.
- Updated widget tests to assert the FAB inset and shared nav margin contract.

## Verification
- `fvm dart format --page-width 110 ...`
- `fvm flutter test test/features/items/items_screen_test.dart test/features/dashboard/dashboard_screen_test.dart`
- `fvm flutter analyze`
- `fvm flutter test test/features/home/home_loading_state_test.dart test/features/offers/offers_screen_test.dart test/features/orders/orders_screen_test.dart test/features/settings/settings_screen_test.dart`
