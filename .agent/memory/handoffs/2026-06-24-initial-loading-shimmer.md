# Handoff: Initial Loading Shimmer

## Context

User reported Home and other screens showing dummy data while real API data loads.

## Root Cause

API-backed controllers were seeded with design fallback data, then `onInit()` started async API loads. Views rendered controller data immediately, so fallback values appeared as if they were production data during the first request.

## Fix

- Added `hasLoaded` and `isInitialLoading` to Home, Items, Offers, Orders, History, Settings, Payouts, and Ratings controllers.
- Set `hasLoaded = true` only after the first load future finishes.
- Added reusable `InitialLoadingSkeleton` and `ScreenInitialShimmer` in `core/widgets/shimmer.dart`.
- Added `HomeInitialShimmer` for the Home first-load layout.
- Gated API-backed screens/routes so first load shows skeletons instead of dummy data.
- Kept existing fallback behavior after load completion/failure.
- Updated widget tests to wait one pump for fake service loads before asserting loaded content.

## Tests

- Added `test/features/home/home_loading_state_test.dart`.
- Updated API integration tests to assert `hasLoaded` / `isInitialLoading`.

## Verification So Far

- `fvm flutter test test/features/home/home_api_integration_test.dart test/features/home/home_loading_state_test.dart test/features/items/items_api_integration_test.dart test/features/offers/offers_api_integration_test.dart test/features/orders/orders_api_integration_test.dart test/features/history/history_api_integration_test.dart test/features/settings/settings_api_integration_test.dart test/features/payouts/payouts_api_integration_test.dart test/features/ratings/ratings_api_integration_test.dart` -> passed.
- `fvm flutter test test/features/dashboard/dashboard_screen_test.dart test/features/items/items_screen_test.dart test/features/offers/offers_screen_test.dart test/features/orders/orders_screen_test.dart test/features/history/history_screen_test.dart test/features/settings/settings_screen_test.dart test/features/payouts/payouts_screen_test.dart test/features/ratings/ratings_chat_screen_test.dart` -> passed.
- `fvm flutter analyze` -> no issues found.
- `fvm flutter test` -> 104 tests passed.
- `code-review-graph build` -> 99 files, 512 nodes, 2095 edges.
