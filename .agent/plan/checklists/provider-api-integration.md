# Checklist: provider-api-integration

> **Status:** Complete; remaining old gaps were closed by provider-production-readiness
> **Swagger:** `Gift App Backend 0.1.0`, refreshed 2026-06-23
> **Correct namespace:** singular `/api/v1/provider/...`
> **Architecture:** `Controller -> Service -> Repository -> ApiClient`
> **Repo rule:** primitive/map input only, `ApiResult<Response>` output only

---

### Analysis ✅

- [x] Read `.agent/brain/BRAIN.md`.
- [x] Read `.agent/skills/flutter/SKILL.md`.
- [x] Read `.agent/skills/flutter/architecture.md`.
- [x] Read `.agent/skills/flutter/workflows.md`.
- [x] Read `.agent/skills/flutter/conventions.md`.
- [x] Read `superpowers:writing-plans`.
- [x] Refreshed Swagger JSON from `https://gift.dcodax.net/docs-json`.
- [x] Confirmed `https://gift.dcodax.net/` can remain app base URL.
- [x] Confirmed protected provider APIs require bearer JWT.
- [x] Confirmed public category lookup response shape.
- [x] Audited current auth model/repo/service/controller boundaries.
- [x] Documented API analysis in `docs/api/provider_api_research.md`.
- [x] Wrote implementation plan in `docs/superpowers/plans/2026-06-23-provider-api-integration.md`.

---

### Phase 1: Auth Boundary Cleanup ✅

- [x] Added `test/features/auth/auth_architecture_test.dart` to lock auth boundary rules.
- [x] Split `lib/features/auth/data/model/models.dart` into focused model files.
- [x] Removed single-field request models:
  - `RefreshTokenRequestModel`
  - `ForgotPasswordRequestModel`
  - `ResendOtpRequestModel`
  - `ResendVerificationEmailRequestModel`
  - `VerifyEmailRequestModel`
- [x] Added `RegisterRequestModel` for provider signup because Swagger body has many fields.
- [x] Changed `AuthRepo` methods so repo accepts `Map<String, dynamic>` bodies or primitive ids only.
- [x] Moved every `request.toJson()` call from repo implementation into service implementation.
- [x] Moved auth form keys/text controllers out of `AuthController` into widgets before wiring real auth screens.
- [x] Added `SessionRepo` so auth service depends only on repo abstractions, not `ApiClient`/`SharedPreferences`.
- [x] Removed direct persistence access from `AuthController` and `AuthPreferenceMixin`.
- [x] Updated `AGENTS.md` and `.agent/skills/flutter/architecture.md` with strict repo-only service dependency rule.
- [x] Verified:
  - `fvm flutter test test/features/auth/auth_architecture_test.dart`
  - `fvm flutter test test/features/auth/provider_auth_flow_test.dart`
  - `fvm flutter analyze`

---

### Phase 2: Core API Prep ✅

- [x] Add failing test for `ApiErrorParser` list-shaped `message`.
- [x] Update `ApiErrorParser` for top-level `message: []` and nested `error.message: []`.
- [x] Add provider endpoint constants to `Endpoints`.
- [x] Add shared envelope/meta parsing helper only if repeated service parsing becomes noisy.

---

### Phase 3: Auth / Session API ✅

- [x] Wire provider registration to `POST /api/v1/auth/providers/register`.
- [x] Wire login to `POST /api/v1/auth/login`.
- [x] Wire refresh to `POST /api/v1/auth/refresh`.
- [x] Wire logout to `POST /api/v1/auth/logout`.
- [x] Wire `GET/PATCH /api/v1/auth/me`.
- [x] Wire password reset/change password.
- [x] Wire session list/logout-all/delete-session routes.
- [x] Verify provider role before dashboard routing.

---

### Phase 4: Signup Categories ✅

- [x] Add category model for provider business categories.
- [x] Wire `GET /api/v1/provider-business-categories/lookup`.
- [x] Feed register wizard category dropdown from API.

---

### Phase 5: Dashboard / Home

- [x] Add dashboard response models.
- [x] Wire `GET /api/v1/provider/dashboard`.
- [x] Map provider, operational summary, performance, and recent orders into current Home UI.

---

### Phase 6: Items / Inventory ✅

- [x] Add inventory query model for list filters.
- [x] Wire inventory list and stats reads.
- [x] Wire inventory lookup.
- [x] Wire inventory detail.
- [x] Wire availability/status PATCH update.
- [x] Wire inventory delete.
- [x] Keep add/edit form controllers in route widgets.
- [x] Map backend inventory statuses to local enum safely.
- [x] Wire inventory create. Completed in `items-create-edit-production-flow.md`.
- [x] Resolve Add Item stock mismatch before wiring create. Stock fields are not serialized because Swagger create/update does not support them.

---

### Phase 7: Offers ✅

- [x] Add offer query/body models where justified.
- [x] Wire offer list/detail/create/update/delete service/repo/controller methods.
- [x] Map backend offer statuses to local enum safely.
- [x] Use inventory lookup for item selection in Create Offer UI. Completed in `offers-create-edit-production-flow.md`.
- [x] Wire Create Offer screen submit after item/title/date inputs are real.

---

### Phase 8: Orders ✅

- [x] Add order query/action/checklist models where justified.
- [x] Wire list/summary/reject-reasons/detail/action/timeline/checklist endpoints.
- [x] Map backend statuses without dropping unknown statuses by preserving `rawStatus`.
- [x] Live-check list/summary/reject-reasons with approved QA provider.
- [x] Document that detail/action/timeline/checklist live checks need a real provider order id.

---

### Phase 9: History / Analytics ✅

- [x] Wire order history endpoint.
- [x] Wire performance, revenue analytics, ratings analytics, recent orders, and export endpoints.
- [x] Keep History as pushed route feature.
- [x] Live-check all History/Analytics endpoints with approved QA provider.

---

### Phase 10: Settings / Business Info

- [x] Wire provider business info get/update.
- [x] Wire auth profile get/update.
- [x] Keep approval/status/admin-only fields read-only.

---

### Phase 11: Payouts ✅

- [x] Wire payout summary with temporary chart fallback from payout history. Updated 2026-06-29:
  live Swagger exposes `/api/v1/provider/earnings/summary`, `/chart`, and `/ledger`, so the
  next payout/earnings pass should use those endpoints instead of deriving charts from payouts.
- [x] Wire payout history/summary/preview/request/detail/cancel.
- [x] Wire payout methods list/create/detail/update/delete/default/verify.
- [x] Generate payout idempotency key outside widgets.
- [x] Preserve successful empty payout/method responses and use dummy data only on API failure.

---

### Phase 12: Ratings / Reviews ✅

- [x] Wire review summary/filter-options/list/detail.
- [x] Wire public response create/update/delete.
- [x] Keep chat integration separate until chat endpoints are researched.

---

### Later: Refund Requests ✅

- [x] Build UI. Completed under `history/refunds` production slice.
- [x] Wire refund request APIs. Completed in the refunds feature slice and tracked by `provider-production-readiness.md`.
