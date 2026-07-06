# Ratings / Reviews API Contract

Last updated: 2026-07-01

Provider reviews are now wired through:

- `RatingsController -> RatingsService -> RatingsRepo -> ApiClient`
- `RatingsRepo` accepts primitive strings/maps only and returns `ApiResult<Response>`
- `RatingsServiceImpl` serializes response request models and parses backend envelopes into plain rating/review models
- Chat has moved to the separate `features/chat` API slice because Swagger exposes it as generic `/api/v1/chats...`

## Provider Review Endpoints

| Method | Path | App Use |
| --- | --- | --- |
| `GET` | `/api/v1/provider/reviews/summary` | Rating average, review count, and star distribution |
| `GET` | `/api/v1/provider/reviews/filter-options` | Rating and response filter metadata |
| `GET` | `/api/v1/provider/reviews` | Provider review list |
| `GET` | `/api/v1/provider/reviews/{id}` | Provider review detail |
| `POST` | `/api/v1/provider/reviews/{id}/response` | Create public provider response |
| `PATCH` | `/api/v1/provider/reviews/{id}/response` | Update public provider response |
| `DELETE` | `/api/v1/provider/reviews/{id}/response` | Delete public provider response |

`GET /api/v1/provider/reviews` supports:

- `page`
- `limit`
- `rating`
- `hasResponse`
- `search`
- `sortBy`: `createdAt` or `rating`
- `sortOrder`: `ASC` or `DESC`

`ReviewResponseDto` body:

```json
{
  "body": "Thank you for your kind words, Sarah."
}
```

## Mapping Notes

- Local `ReviewStatus.newReview` maps to `hasResponse=false`.
- Local `ReviewStatus.replied` maps to `hasResponse=true`.
- Successful empty review lists are preserved as empty real backend state.
- Dummy review data is used only when API calls fail, so offline UI tests and unauthenticated review routes still render.
- Chat fallback data now lives under `features/chat`; Ratings keeps only review summary/list/filter/response state.

## Live QA Results

Executed with approved Gmail QA provider on 2026-06-24:

| Endpoint | Result |
| --- | --- |
| `GET /api/v1/provider/reviews/summary` | `success=true`, `averageRating=0`, `reviewCount=0`, zero distribution |
| `GET /api/v1/provider/reviews/filter-options` | `success=true`, ratings `5,4,3,2,1`, response filters `ALL`, `WITH_RESPONSE`, `WITHOUT_RESPONSE` |
| `GET /api/v1/provider/reviews?limit=5` | `success=true`, empty `data`, pagination total `0` |

## Tests

- `test/features/ratings/ratings_api_integration_test.dart`
- `test/features/ratings/ratings_chat_screen_test.dart`
