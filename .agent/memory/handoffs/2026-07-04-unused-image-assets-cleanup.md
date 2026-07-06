# Handoff: unused-image-assets-cleanup

**Date:** 2026-07-04
**Status:** Complete

## Scope

Removed unused/dummy bundled image assets for orders and ratings.

## Changes

- Deleted `assets/images/orders/` and `assets/images/ratings/`.
- Removed both folders from `pubspec.yaml`.
- Removed related constants from `lib/core/utils/images.dart`.
- Orders now use API image URLs when available; otherwise they render initials placeholders.
- Order details no longer inject a local shoe image fallback.
- Ratings and chat avatars now render initials instead of bundled avatar images.
- Chat image messages now render a neutral placeholder when no media asset is available.
- Added a production contract test to prevent re-bundling the removed folders.

## Verification

- RED confirmed first:
  - `fvm flutter test test/production/no_dummy_data_contract_test.dart`
  - Failed on existing folders, pubspec entries, and image constants.
- GREEN:
  - `fvm dart format --page-width 110 ...`
  - `fvm flutter test test/production/no_dummy_data_contract_test.dart`
  - `fvm flutter test test/features/orders/orders_screen_test.dart test/features/orders/orders_api_integration_test.dart test/features/ratings/ratings_chat_screen_test.dart test/features/ratings/ratings_api_integration_test.dart`
  - `fvm flutter analyze`
  - `fvm flutter test`
  - `git diff --check`
