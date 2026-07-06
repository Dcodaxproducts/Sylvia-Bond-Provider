# Checklist: settings-api

> **Status:** Complete
> **Scope:** Settings profile and provider business info API integration
> **Architecture:** Controller -> Service -> Repository -> ApiClient
> **Repo rule:** primitive/map input only, `ApiResult<Response>` output only

---

### API Research ✅

- [x] Refreshed Swagger from `https://gift.dcodax.net/docs-json`.
- [x] Confirmed `GET/PATCH /api/v1/auth/me`.
- [x] Confirmed `GET/PATCH /api/v1/provider/business-info`.
- [x] Live-checked safe GET endpoints with approved Gmail QA provider.
- [x] Skipped live PATCH mutation to avoid changing QA business/profile data.

---

### Tests ✅

- [x] Added `test/features/settings/settings_api_integration_test.dart`.
- [x] Locked repo endpoint calls and map-only request bodies.
- [x] Locked service response parsing and request serialization.
- [x] Locked controller plain-state behavior.
- [x] Locked settings model split and service/controller boundary rules.

---

### Implementation ✅

- [x] Added `Endpoints.providerBusinessInfo`.
- [x] Added `SettingsRepo` API contract and `SettingsRepoImpl(apiClient: Get.find())` binding.
- [x] Split settings models into focused files with a `models.dart` barrel.
- [x] Added profile and business info request models.
- [x] Kept `approvalStatus`, `status`, and `verificationRequired` read-only.
- [x] Updated `SettingsServiceImpl` to parse live envelopes.
- [x] Updated `SettingsController` with async load/update methods and loading flags.
- [x] Updated affected settings, payouts, and ratings widget tests with isolated fake API clients.

---

### Verification ✅

- [x] `fvm flutter test test/features/settings/settings_api_integration_test.dart`
- [x] `fvm flutter test test/features/settings/settings_screen_test.dart`
- [x] `fvm flutter test test/features/payouts/payouts_screen_test.dart`
- [x] `fvm flutter test test/features/ratings/ratings_chat_screen_test.dart`
- [x] `fvm flutter analyze`
- [x] `fvm flutter test`
