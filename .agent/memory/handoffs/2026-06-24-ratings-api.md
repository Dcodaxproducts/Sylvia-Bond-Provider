# Handoff: Ratings API

## Summary

Phase 12 provider ratings/reviews API is wired.

Implemented:

- Provider review endpoint constants in `Endpoints`.
- Focused ratings model files with `models.dart` barrel; removed `ratings_models.dart`.
- `RatingsRepoImpl(apiClient: Get.find())` for review summary, filter-options, list, detail, and response create/update/delete.
- `RatingsServiceImpl` parsing and response request-model serialization.
- `RatingsController` async loading/saving state, safe empty review/detail fallback, and API-backed public response actions.
- `ReviewResponseForm`/inline reply flow can continue calling the controller while the controller handles API success.
- Docs/checklists updated for live QA results.

## Live API Notes

Approved Gmail QA provider on 2026-06-24:

- Summary: success, average rating `0`, review count `0`, zero distribution.
- Filter options: success, ratings `5..1`, response filters `ALL`, `WITH_RESPONSE`, `WITHOUT_RESPONSE`.
- Review list: success, empty `data`, pagination total `0`.

Chat endpoints are generic `/api/v1/chats...` and remain local-only for now.

## Verification

- `fvm flutter test test/features/ratings/ratings_api_integration_test.dart`
- `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart`
- `fvm flutter analyze`
- `fvm flutter test` — 96 tests passed
