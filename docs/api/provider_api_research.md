# Provider API Analysis

Source: `http://167.253.157.71:3000/docs` / `https://gift.dcodax.net/docs-json`

Checked: 2026-06-23

Refreshed: 2026-06-23 during auth API integration phase 1.

## Confirmed Environment

- Swagger title/version: `Gift App Backend 0.1.0`
- `https://gift.dcodax.net/docs-json` serves the same OpenAPI JSON as the IP docs URL.
- Current app base URL can stay `https://gift.dcodax.net/`.
- `GET /api/v1/provider/dashboard` returns `401 Missing bearer token` without JWT, which confirms the provider API is live and protected.
- `GET /api/v1/provider-business-categories/lookup?limit=5` is public and returned live categories.
- `POST /api/v1/auth/login` with invalid credentials returns the standard error envelope:
  `success=false`, `data=null`, top-level `message`, nested `error.code/message`, and `meta.statusCode`.
- `POST /api/v1/auth/guest/session` returns a live success envelope with direct session fields under `data`:
  `guestSessionId`, `accessToken`, `tokenType`, `role`, `capabilities`, `expiresAt`, and `guestAccess`.
- `docs/api/provider_test_account.md` contains the current QA provider account created through public provider registration.
  The account exists, but email verification is blocked because backend mail delivery is unavailable.

## Strict Architecture Rules For Integration

Use these as hard rules before API work:

- Controller owns plain UI state/loading/errors and calls service only.
- Widget state owns `TextEditingController`, `GlobalKey<FormState>`, `FocusNode`, and local form primitives.
- Service owns request model use, `toJson`, response envelope unwrap, `jsonDecode`, parsing, use-case decisions, and returns plain models/bools/lists/null.
- Service depends on repository abstractions only. No `ApiClient`, `SharedPreferences`, `SharedKeys`, or header updates in services.
- API repositories call `ApiClient` and return `ApiResult<Response>`.
- Local/session repositories own persistence and header-sync data-source details.
- Repository must not accept request/response models.
- Repository must not return request/response models.
- Repository can accept primitive path values, serialized body maps, and serialized query maps.
- Request models are only useful for real multi-field/nested request bodies. Single-field wrappers are noise.
- Endpoint strings live only in `Endpoints`.

Correct call shape:

```dart
// Controller
await authService.forgotPassword(email: email);

// Service
await authRepo.forgotPassword(<String, dynamic>{'email': email});

// Repository
Future<ApiResult<Response>> forgotPassword(Map<String, dynamic> body) async =>
    await apiClient.post(Endpoints.authForgotPassword, body);
```

## Existing Code Boundary Problems

### `lib/features/auth/data/model/models.dart`

`models.dart` is now only an export barrel. The concrete auth models live in focused files.

Classes that should become separate model files:

- `LoginResultModel`
- `SessionResponseModel`
- `SessionModel`
- `UserModel`
- `RegisterRequestModel` for provider signup fields from Swagger

Request classes that are single-field wrappers and should be removed:

- `RefreshTokenRequestModel`
- `ForgotPasswordRequestModel`
- `ResendOtpRequestModel`
- `ResendVerificationEmailRequestModel`
- `VerifyEmailRequestModel`

Request classes that may remain only if the service boundary still benefits from them:

- `ResetPasswordRequestModel` because it has `email`, `otp`, `newPassword`.
- `ChangePasswordRequestModel` can be primitives or a request model; it has only 2 fields, so a model is not required by the skill.
- `VerifyResetOtpRequestModel` can be primitives or a request model; it has only 2 fields, so a model is not required.
- `LoginRequestModel` can be primitives or a request model; it has only 2 fields, so a model is not required.
- `RegisterRequestModel` should exist because provider signup has many fields and nested values.

### `lib/features/auth/data/repository/auth_repo.dart`

Current issue: every mutating repo method accepts request models, for example:

```dart
Future<ApiResult<Response>> login(LoginRequestModel request);
Future<ApiResult<Response>> forgotPassword(ForgotPasswordRequestModel request);
```

Correct shape:

```dart
Future<ApiResult<Response>> login(Map<String, dynamic> body);
Future<ApiResult<Response>> forgotPassword(Map<String, dynamic> body);
Future<ApiResult<Response>> session(String id);
```

### `lib/features/auth/data/repository/auth_repo_impl.dart`

Current issue: repo calls `request.toJson()`. That is service/domain work leaking into the API-only repository.

Correct shape:

```dart
Future<ApiResult<Response>> login(Map<String, dynamic> body) async =>
    await apiClient.post(Endpoints.authLogin, body);
```

### `lib/features/auth/domain/service/auth_service_impl.dart`

Current issue: service forwards request models to repo. It should serialize request models or primitive args before repo calls.

Correct shape:

```dart
Future<LoginResultModel> login({required String email, required String password}) async {
  final ApiResult<Response> result = await authRepo.login(<String, dynamic>{
    'email': email,
    'password': password,
  });
  // parse response here
}
```

### `lib/features/auth/presentation/controller/auth_controller.dart`

Current issue: controller owns `GlobalKey<FormState>` and `TextEditingController`s. Earlier project-specific correction says widgets own Flutter form primitives; controller owns plain feature state and actions.

Correct direction:

- Login/register widgets own form keys and text controllers.
- Controller/service methods accept plain values or approved request models.
- Controller keeps loading/session/email verification state only.

### Dummy Feature Repos

Items, Offers, Orders, History, Payouts, Ratings, and Settings repos are empty scaffolds. They are not currently violating repo return types, but their future API methods must follow the same rule: primitive/map in, `ApiResult<Response>` out.

## Backend Envelope

Successful responses generally use:

```json
{
  "success": true,
  "data": {},
  "message": "Provider dashboard fetched successfully.",
  "meta": {
    "page": 1,
    "limit": 10,
    "total": 1,
    "totalPages": 1
  }
}
```

Errors use:

```json
{
  "success": false,
  "data": null,
  "message": "Invalid credentials",
  "error": {
    "code": "UnauthorizedException",
    "message": "Invalid credentials"
  },
  "meta": {
    "statusCode": 401,
    "timestamp": "2026-06-23T05:31:18.664Z"
  }
}
```

Validation errors can use a list:

```json
{
  "message": ["password must be longer than or equal to 8 characters"]
}
```

Plan implication: `ApiErrorParser` should support top-level and nested list messages before auth implementation.

## Provider Namespace

Use singular provider self-service routes:

- `/api/v1/provider/dashboard`
- `/api/v1/provider/inventory`
- `/api/v1/provider/offers`
- `/api/v1/provider/orders`
- `/api/v1/provider/payouts`
- `/api/v1/provider/payout-methods`
- `/api/v1/provider/reviews`
- `/api/v1/provider/business-info`

Do not use plural `/api/v1/providers/...`; that is admin provider management.

## Endpoint Groups

### Auth

- `POST /api/v1/auth/providers/register` -> `RegisterProviderDto`
- `POST /api/v1/auth/login` -> `LoginDto`
- `POST /api/v1/auth/refresh` -> `RefreshDto`
- `POST /api/v1/auth/logout`
- `POST /api/v1/auth/forgot-password` -> `ForgotPasswordDto`
- `POST /api/v1/auth/verify-reset-otp` -> `VerifyResetOtpDto`
- `POST /api/v1/auth/reset-password` -> `ResetPasswordDto`
- `PATCH /api/v1/auth/change-password` -> `ChangePasswordDto`
- `GET /api/v1/auth/me`
- `PATCH /api/v1/auth/me` -> `UpdateOwnProfileDto`
- `GET /api/v1/auth/sessions`
- `POST /api/v1/auth/sessions/logout-all`
- `DELETE /api/v1/auth/sessions/{id}`
- `DELETE /api/v1/auth/account`
- `POST /api/v1/auth/cancel-deletion`

Auth integration notes:

- `RegisterProviderDto.location` uses `{ "lat": number, "lng": number }`; the app request model must not send `latitude` / `longitude`.
- Success envelopes can contain direct token fields in `data`, as confirmed by the live guest-session endpoint.
- Service parsing also accepts a nested `tokens` map so login/refresh remain stable if the backend returns `{ data: { tokens, user } }`.
- Backend validation can return `message` as a list, or `error.message` as a list; `ApiErrorParser` must surface the first message.
- Public provider registration may create the account before email delivery fails. In the current environment, the QA provider returns `EMAIL_NOT_VERIFIED` on login and duplicate registration returns `User already exists`.

### Provider Signup Metadata

- `GET /api/v1/provider-business-categories/lookup`

Query: `page`, `limit`, `search`, `isActive`.

Live data fields: `id`, `name`, `slug`, `description`, `iconKey`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`.

### Dashboard/Home

- `GET /api/v1/provider/dashboard`

Response example maps to Home tab:

- `provider`
- `operationalSummary`
- `performance`
- `recentOrders`

### Items/Inventory

- `GET /api/v1/provider/inventory`
- `POST /api/v1/provider/inventory`
- `GET /api/v1/provider/inventory/stats`
- `GET /api/v1/provider/inventory/lookup`
- `GET /api/v1/provider/inventory/{id}`
- `PATCH /api/v1/provider/inventory/{id}`
- `DELETE /api/v1/provider/inventory/{id}`

Important query/status values:

- status: `ALL`, `ACTIVE`, `INACTIVE`, `PENDING`, `REJECTED`
- sortBy: `createdAt`, `name`, `price`
- sortOrder: `ASC`, `DESC`

Create body requires `name`, `price`, `categoryId`.

### Offers

- `GET /api/v1/provider/offers`
- `POST /api/v1/provider/offers`
- `GET /api/v1/provider/offers/{id}`
- `PATCH /api/v1/provider/offers/{id}`
- `DELETE /api/v1/provider/offers/{id}`

Offer statuses: `ALL`, `ACTIVE`, `SCHEDULED`, `EXPIRED`, `INACTIVE`, `PENDING`, `REJECTED`.

Create body requires `itemId`, `title`, `discountType`, `discountValue`, `startDate`.

### Orders

- `GET /api/v1/provider/orders`
- `GET /api/v1/provider/orders/summary`
- `GET /api/v1/provider/orders/reject-reasons`
- `GET /api/v1/provider/orders/{id}`
- `POST /api/v1/provider/orders/{id}/action`
- `GET /api/v1/provider/orders/{id}/timeline`
- `GET /api/v1/provider/orders/{id}/checklist`
- `PATCH /api/v1/provider/orders/{id}/checklist`

Order action values: `ACCEPT`, `REJECT`, `UPDATE_STATUS`, `FULFILL`.

Action body (`ProviderOrderActionDto`) requires `action`; optional fields include `status`,
`reason`, `comment`, `note`, `carrier`, `trackingNumber`, `estimatedDeliveryAt`, `dispatchAt`,
and `notifyCustomer`.

Live approved-provider check on 2026-06-23: order list returned success with no orders, summary
returned zero counts/revenue in `PKR`, and reject reasons returned backend keys/labels. Detail,
timeline, action, and checklist still need a provider order id for live verification.

### History/Analytics

- `GET /api/v1/provider/orders/history`
- `GET /api/v1/provider/orders/performance`
- `GET /api/v1/provider/orders/analytics/revenue`
- `GET /api/v1/provider/orders/analytics/ratings`
- `GET /api/v1/provider/orders/recent`
- `GET /api/v1/provider/orders/export`

Live approved-provider check on 2026-06-23: history and recent returned successful empty lists,
performance/revenue/ratings returned zero analytics in `PKR`, and export returned a CSV header row.

### Settings/Business Info

- `GET /api/v1/provider/business-info`
- `PATCH /api/v1/provider/business-info`
- `GET /api/v1/auth/me`
- `PATCH /api/v1/auth/me`
- `PATCH /api/v1/auth/change-password`
- session routes under `/api/v1/auth/sessions`

Provider app must not update approval/status/admin fields.

### Payouts

Earnings:

- `GET /api/v1/provider/earnings/summary`
- `GET /api/v1/provider/earnings/chart`
- `GET /api/v1/provider/earnings/ledger`

Payouts:

- `GET /api/v1/provider/payouts`
- `GET /api/v1/provider/payouts/summary`
- `GET /api/v1/provider/payouts/preview`
- `POST /api/v1/provider/payouts/request`
- `GET /api/v1/provider/payouts/{id}`
- `POST /api/v1/provider/payouts/{id}/action`

Payout methods:

- `GET /api/v1/provider/payout-methods`
- `POST /api/v1/provider/payout-methods/bank-accounts`
- `GET /api/v1/provider/payout-methods/{id}`
- `PATCH /api/v1/provider/payout-methods/{id}`
- `DELETE /api/v1/provider/payout-methods/{id}`
- `PATCH /api/v1/provider/payout-methods/{id}/default`
- `POST /api/v1/provider/payout-methods/{id}/verify`

### Ratings/Reviews

- `GET /api/v1/provider/reviews/summary`
- `GET /api/v1/provider/reviews/filter-options`
- `GET /api/v1/provider/reviews`
- `GET /api/v1/provider/reviews/{id}`
- `POST /api/v1/provider/reviews/{id}/response`
- `PATCH /api/v1/provider/reviews/{id}/response`
- `DELETE /api/v1/provider/reviews/{id}/response`

### Refund Requests

Refund routes exist, but no active UI has been built yet:

- `GET /api/v1/provider/refund-requests`
- `GET /api/v1/provider/refund-requests/summary`
- `GET /api/v1/provider/refund-requests/reject-reasons`
- `GET /api/v1/provider/refund-requests/{id}`
- `POST /api/v1/provider/refund-requests/{id}/action`

## Integration Order

1. Architecture cleanup for Auth boundaries.
2. Core API parser/endpoints.
3. Auth/session/provider registration.
4. Signup category lookup.
5. Dashboard/Home.
6. Items/Inventory.
7. Offers.
8. Orders.
9. History/Analytics.
10. Settings/Business Info.
11. Payouts/Payout Methods.
12. Ratings/Reviews.
13. Refunds only after UI request.

## Open Questions

- Need real provider credentials to verify authenticated response shapes.
- Several Swagger responses have no schema/example; each feature should verify live authenticated payloads before final parser assumptions.
- Inventory uses `imageUrls`; media upload integration needs separate research.
- Chat UI exists locally, but provider chat/thread endpoints need separate research.
