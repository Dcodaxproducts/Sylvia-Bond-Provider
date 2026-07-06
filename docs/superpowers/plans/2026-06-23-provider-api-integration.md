# Provider API Integration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace dummy provider app data with real provider APIs while first correcting model/repo/service/controller boundaries.

**Architecture:** Controllers call services and only receive plain models/bools/lists/null. Services own request serialization, response envelope parsing, persistence decisions, and dummy fallback decisions. Repositories are API-only and accept primitive path values, serialized body maps, and serialized query maps while returning only `ApiResult<Response>`.

**Tech Stack:** Flutter, GetX, `http`, `SharedPreferences`, existing `ApiClient`, existing `ApiResult<Response>`, Swagger `Gift App Backend 0.1.0`.

---

## File Structure

### Core

- Modify: `lib/core/api/error.dart` — parse backend list-shaped validation messages.
- Modify: `lib/core/utils/endpoints.dart` — add missing provider endpoint constants.
- Test: `test/core/api/api_error_parser_test.dart` — focused parser regression tests.

### Auth

- Split: `lib/features/auth/data/model/models.dart`
- Create: `lib/features/auth/data/model/login_result_model.dart`
- Create: `lib/features/auth/data/model/session_response_model.dart`
- Create: `lib/features/auth/data/model/session_model.dart`
- Create: `lib/features/auth/data/model/user_model.dart`
- Create: `lib/features/auth/data/model/provider_register_request_model.dart`
- Create as needed: `lib/features/auth/data/model/reset_password_request_model.dart`
- Modify: `lib/features/auth/data/repository/auth_repo.dart`
- Modify: `lib/features/auth/data/repository/auth_repo_impl.dart`
- Modify: `lib/features/auth/domain/service/auth_service.dart`
- Modify: `lib/features/auth/domain/service/auth_service_impl.dart`
- Modify: `lib/features/auth/presentation/controller/auth_controller.dart`
- Modify auth views/widgets so form keys/controllers live in widget state, not controller.

### Provider Feature API Swaps

- Modify: `lib/features/home/data/model/models.dart` — barrel only.
- Create/modify: focused Home model files under `lib/features/home/data/model/`.
- Create/modify: dummy fallback data under `lib/features/home/data/model/dummy/`.
- Add/modify: feature request/response models in each feature only when they carry real response data or 3+ request fields.
- Modify each feature repo/service/controller in this order:
  1. `home`
  2. `items`
  3. `offers`
  4. `orders`
  5. `history`
  6. `settings`
  7. `payouts`
  8. `ratings`

---

### Task 1: Core Parser TDD

**Files:**

- Create: `test/core/api/api_error_parser_test.dart`
- Modify: `lib/core/api/error.dart`

- [ ] **Step 1: Write failing tests**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sylvia_bond_provider/core/api/error.dart';

void main() {
  group('ApiErrorParser', () {
    test('parses first validation message when message is a list', () {
      const String body =
          '{"message":["password must be longer than or equal to 8 characters","email must be valid"]}';

      expect(ApiErrorParser.parse(body), 'password must be longer than or equal to 8 characters');
    });

    test('parses first nested validation message when error message is a list', () {
      const String body =
          '{"error":{"message":["businessName should not be empty","businessCategoryId should not be empty"]}}';

      expect(ApiErrorParser.parse(body), 'businessName should not be empty');
    });
  });
}
```

- [ ] **Step 2: Verify red**

Run:

```bash
fvm flutter test test/core/api/api_error_parser_test.dart
```

Expected: both tests fail with `Actual: <null>`.

- [ ] **Step 3: Implement minimal parser helper**

In `lib/core/api/error.dart`, change `_parseMessage` and `_parseSingleError` to call:

```dart
static String? _firstMessage(dynamic value) {
  if (value is String) return value;
  if (value is List && value.isNotEmpty) return value.first.toString();
  return null;
}
```

- [ ] **Step 4: Verify green**

Run:

```bash
fvm dart format --page-width 110 lib/core/api/error.dart test/core/api/api_error_parser_test.dart
fvm flutter test test/core/api/api_error_parser_test.dart
```

Expected: `All tests passed!`

---

### Task 2: Endpoint Constants

**Files:**

- Modify: `lib/core/utils/endpoints.dart`

- [ ] **Step 1: Add provider constants**

Add constants for:

```dart
static const String providerBusinessCategoriesLookup = 'api/v1/provider-business-categories/lookup';
static const String providerDashboard = 'api/v1/provider/dashboard';
static const String providerInventory = 'api/v1/provider/inventory';
static const String providerOffers = 'api/v1/provider/offers';
static const String providerOrders = 'api/v1/provider/orders';
static const String providerBusinessInfo = 'api/v1/provider/business-info';
static const String providerPayouts = 'api/v1/provider/payouts';
static const String providerPayoutMethods = 'api/v1/provider/payout-methods';
static const String providerReviews = 'api/v1/provider/reviews';
```

Add additional suffix/prefix constants for path-id operations only where needed by implementation.

- [ ] **Step 2: Verify**

Run:

```bash
fvm dart format --page-width 110 lib/core/utils/endpoints.dart
fvm flutter analyze
```

Expected: `No issues found!`

---

### Task 3: Auth Model Split And Repo Boundary

**Files:**

- Split/modify files listed in the Auth section above.
- Test existing auth widget tests and add source-level boundary tests if needed.

- [ ] **Step 1: Split auth model file**

Keep model files focused:

- `session_model.dart` contains `SessionModel`.
- `user_model.dart` contains `UserModel`.
- `session_response_model.dart` contains `SessionResponseModel`.
- `login_result_model.dart` contains `LoginResultModel`.
- `register_request_model.dart` contains `RegisterRequestModel`.

- [ ] **Step 2: Remove single-field request models**

Remove these classes and replace call sites with primitive service params:

- `RefreshTokenRequestModel`
- `ForgotPasswordRequestModel`
- `ResendOtpRequestModel`
- `ResendVerificationEmailRequestModel`
- `VerifyEmailRequestModel`

- [ ] **Step 3: Change repo signatures**

Repo signatures must look like:

```dart
Future<ApiResult<Response>> login(Map<String, dynamic> body);
Future<ApiResult<Response>> register(Map<String, dynamic> body);
Future<ApiResult<Response>> refresh(Map<String, dynamic> body);
Future<ApiResult<Response>> forgotPassword(Map<String, dynamic> body);
Future<ApiResult<Response>> verifyEmail(Map<String, dynamic> body);
Future<ApiResult<Response>> session(String id);
```

No repo method accepts request/response models.

- [ ] **Step 4: Move serialization into service**

Service calls repo like:

```dart
final ApiResult<Response> result = await authRepo.forgotPassword(<String, dynamic>{
  'email': email,
});
```

For provider registration:

```dart
final ApiResult<Response> result = await authRepo.register(request.toJson());
```

- [ ] **Step 5: Verify**

Run:

```bash
fvm dart format --page-width 110 lib/features/auth
fvm flutter analyze
fvm flutter test test/features/auth/provider_auth_flow_test.dart
```

Expected: analyze clean and auth tests pass.

---

### Task 4: Auth Form Primitive Cleanup

**Files:**

- Modify: `lib/features/auth/presentation/controller/auth_controller.dart`
- Modify: auth login/register widgets/views.

- [ ] **Step 1: Move `GlobalKey<FormState>` and `TextEditingController`s to widgets**

Controller keeps:

```dart
bool _isLoading = false;
bool get isLoading => _isLoading;

SessionModel? _session;
SessionModel? get session => _session;

String _verificationEmail = '';
String get verificationEmail => _verificationEmail;
```

Widgets own/dispose form primitives.

- [ ] **Step 2: Service/controller methods accept plain values**

Controller API:

```dart
Future<bool> login({required String email, required String password});
Future<bool> verifyEmail(String otp);
Future<bool> resendVerificationEmail(String email);
```

- [ ] **Step 3: Verify**

Run:

```bash
fvm dart format --page-width 110 lib/features/auth
fvm flutter analyze
fvm flutter test test/features/auth/provider_auth_flow_test.dart
```

Expected: analyze clean and auth tests pass.

---

### Task 5: Provider Registration And Signup Categories

**Files:**

- Create/modify auth provider register request model.
- Create category lookup model/service/repo under auth or a small provider metadata feature if ownership stays cleaner.

- [ ] **Step 1: Add `RegisterRequestModel`**

Fields must match Swagger `RegisterProviderDto`:

```dart
email, password, businessName, businessCategoryId, businessAddress,
name, firstName, lastName, phone, referralCode, taxId, location,
fulfillmentMethods, autoAcceptOrders
```

- [ ] **Step 2: Wire category lookup**

Repo:

```dart
Future<ApiResult<Response>> lookupProviderBusinessCategories(Map<String, String> queryParams);
```

Service parses envelope `data` into category models.

- [ ] **Step 3: Verify with live public endpoint**

Run app/unit parser test against saved fixture or use service test with sample live response shape.

Expected: categories parse `id` and `name`.

---

### Task 6: Dashboard/Home API Swap

**Files:**

- Modify/create Home repo/service/model files.

- [ ] **Step 1: Add dashboard response parsing**

Parse:

- `provider`
- `operationalSummary`
- `performance`
- `recentOrders`

- [ ] **Step 2: Repo method**

```dart
Future<ApiResult<Response>> dashboard();
```

- [ ] **Step 3: Service method**

```dart
Future<HomeData?> getHomeData();
```

Service parses response and returns `HomeData?`.

- [ ] **Step 4: Verify**

Run:

```bash
fvm flutter analyze
fvm flutter test test/features/dashboard/dashboard_screen_test.dart
```

---

### Task 7: Feature API Swaps

Repeat the same boundary pattern for Items, Offers, Orders, History, Settings, Payouts, and Ratings.

For each feature:

- [ ] Write parser tests/fixtures first.
- [ ] Add endpoint constants only if missing.
- [ ] Repo accepts `Map<String, String>` query params, `Map<String, dynamic>` body, or primitive ids only.
- [ ] Repo returns `Future<ApiResult<Response>>`.
- [ ] Service decodes envelope and returns plain feature models.
- [ ] Controller exposes loading/data/error-free state.
- [ ] Existing widget tests still pass.

Exact order:

1. Items inventory.
2. Offers.
3. Orders.
4. History analytics.
5. Settings business info/profile.
6. Payouts.
7. Ratings/reviews.

---

### Task 8: Final Verification

- [ ] Run:

```bash
fvm flutter analyze
fvm flutter test
```

- [ ] Run a simulator smoke test after credentials are available.
- [ ] Update `docs/api/provider_api_research.md` with any live payload differences.
- [ ] Write handoff in `.agent/memory/handoffs/`.
