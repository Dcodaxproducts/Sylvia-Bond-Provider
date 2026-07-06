# Handoff: Ratings Reviews And Chat Split

## Scope

- Completed Provider Production Readiness Task 10.
- Fixed Respond to Review route CTA from `load_more_reviews` to `send_reply`.
- Wired route-level response form button loading to `RatingsController.isSavingResponse`.
- Added API-backed review filter sheet using `RatingsData.filterOptions`.
- Added review pagination state:
  - `RatingsData.page`
  - `RatingsData.totalPages`
  - `RatingsData.hasMoreReviews`
  - `RatingsController.loadMoreReviews()`
- Split chat out of Ratings into `features/chat`.
- Added chat repo/service/controller/binding/screen/widgets.
- Registered `ChatBinding` in `core/helper/get_di.dart`.
- Removed old chat models/screen/widgets from `features/ratings`.
- Hid unsupported chat attachment/gallery/mic controls until upload URLs are wired into chat request models.

## API Paths

Confirmed from live Swagger on 2026-07-01:

- `GET /api/v1/chats`
- `GET /api/v1/chats/quick-replies`
- `POST /api/v1/chats/threads`
- `GET /api/v1/chats/threads/{threadId}`
- `GET /api/v1/chats/threads/{threadId}/messages`
- `POST /api/v1/chats/threads/{threadId}/messages`
- `PATCH /api/v1/chats/threads/{threadId}/read`
- `PATCH /api/v1/chats/threads/{threadId}/status`

## Verification

- Red check: ratings UI test failed because `send_reply` was missing on Respond to Review.
- Red check: ratings/chat split test failed because `features/chat` binding/controller/screen did not exist.
- `fvm flutter test test/features/ratings/ratings_api_integration_test.dart test/features/ratings/ratings_chat_screen_test.dart` — passed `10/10`.
- `fvm flutter test test/features/ratings/ratings_api_integration_test.dart test/features/ratings/ratings_chat_screen_test.dart test/features/settings/settings_screen_test.dart` — passed `17/17`.
- `fvm flutter analyze` — no issues found.
- `git diff --check` — clean.
- `code-review-graph update --brief` — completed; warned that `HEAD~1` is unavailable, then reported risk score `0.00`.

## Next

Active plan now points to Task 11: History analytics and Refunds.
