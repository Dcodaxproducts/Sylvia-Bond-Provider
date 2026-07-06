# Checklist: ratings-api

> **Status:** In progress
> **Scope:** Provider reviews API integration
> **Architecture:** Controller -> Service -> Repository -> ApiClient
> **Repo rule:** primitive/map input only, `ApiResult<Response>` output only
> **Chat rule:** Keep chat API separate from review API in this phase

---

### API Research ✅

- [x] Refreshed Swagger from `https://gift.dcodax.net/docs-json`.
- [x] Confirmed provider review endpoints:
  - `GET /api/v1/provider/reviews/summary`
  - `GET /api/v1/provider/reviews/filter-options`
  - `GET /api/v1/provider/reviews`
  - `GET /api/v1/provider/reviews/{id}`
  - `POST /api/v1/provider/reviews/{id}/response`
  - `PATCH /api/v1/provider/reviews/{id}/response`
  - `DELETE /api/v1/provider/reviews/{id}/response`
- [x] Confirmed `ReviewResponseDto` body is `{ "body": "..." }`.
- [x] Confirmed chat endpoints are generic `/api/v1/chats...` and stay separate for this phase.
- [x] Live-checked safe GET endpoints with approved Gmail QA provider:
  - summary returned `averageRating=0`, `reviewCount=0`, zero distribution
  - filter-options returned ratings `5..1` and response filters `ALL`, `WITH_RESPONSE`, `WITHOUT_RESPONSE`
  - list returned successful empty `data` with pagination total `0`

---

### Tests ✅

- [x] Add `test/features/ratings/ratings_api_integration_test.dart`.
- [x] Lock repo endpoint calls and primitive/map-only bodies.
- [x] Lock service response parsing for summary, filter options, list, detail, response create/update/delete.
- [x] Lock controller loading, filtering, detail lookup, and response mutation after service success.
- [x] Lock focused rating model files and reject `ratings_models.dart`.

---

### Implementation ✅

- [x] Add provider review endpoint constants to `Endpoints`.
- [x] Split `ratings_models.dart` into focused files with `models.dart` barrel.
- [x] Add request/query models:
  - review list query
  - review response body
- [x] Add API contract to `RatingsRepo` and `RatingsRepoImpl(apiClient: Get.find())`.
- [x] Update `RatingsServiceImpl` to parse live envelopes and serialize request models before repo calls.
- [x] Update `RatingsController` with async load/detail/response actions.
- [x] Keep chat UI local-only until chat API integration gets its own phase.
- [x] Make reviews screens safe when backend returns no reviews.

---

### Verification

- [x] `fvm flutter test test/features/ratings/ratings_api_integration_test.dart`
- [x] `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test`
