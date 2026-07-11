# Checklist: provider-api-contract-refresh-20260709

> **Status:** 8/8 phases done
> **Execution order:** Simple-first. Finish one phase, run its verification, then move forward.
> **Pattern:** Backend Swagger changed category lookup routes, provider register DTO, business-info PATCH DTO, and added provider documents APIs.
> **Correct pattern:** Repos call base list routes with `lookup=true`; request models serialize only Swagger-supported fields; documents own a separate feature layer.

---

## Phase 1: Category Lookup Route Migration ✅

**Complexity:** Small
**Risk:** Low
**Why first:** No UI redesign. Mostly endpoints, query params, and tests.

### Files
- `lib/core/utils/endpoints.dart`
- `lib/features/categories/data/model/business_category_query_model.dart`
- `lib/features/categories/data/repository/category_repo_impl.dart`
- `lib/features/categories/domain/service/category_service_impl.dart`
- `lib/features/items/data/repository/items_repo_impl.dart`
- `lib/features/items/domain/service/items_service_impl.dart`
- `test/features/categories/category_api_integration_test.dart`
- `test/features/items/items_api_integration_test.dart`

### Steps
- [x] Update tests to expect `Endpoints.providerBusinessCategories` with `{'lookup': 'true'}`.
- [x] Update tests to expect `Endpoints.giftCategories` with `{'lookup': 'true'}`.
- [x] Run category/items tests and confirm RED failures from old `/lookup` endpoints.
- [x] Replace stale endpoint constants:
  - `providerBusinessCategoriesLookup` -> `providerBusinessCategories`
  - `giftCategoriesLookup` -> `giftCategories`
- [x] Add provider document endpoint constants for later phases:
  - `providerDocuments`
  - `providerDocumentsMy`
- [x] Update category repo/service to call `/provider-business-categories?lookup=true`.
- [x] Update item gift category repo/service to call `/gift-categories?lookup=true`.
- [x] Run:
  ```bash
  fvm flutter test test/features/categories/category_api_integration_test.dart
  fvm flutter test test/features/items/items_api_integration_test.dart
  ```

### Done When
- [x] Old `/lookup` endpoint constants are gone from active code.
- [x] Category and item API tests pass.

---

## Phase 2: Live Access Check For Gift Categories ✅

**Complexity:** Small
**Risk:** Medium because backend permission may block provider role.
**Why second:** It decides whether Add Item category dropdown can keep using gift categories.

### Files
- `docs/api/provider_api_contract_2026_07_09.md`
- `.agent/memory/handoffs/2026-07-10-provider-api-contract-refresh-phase-2.md`

### Steps
- [x] Verify public provider business category lookup:
  ```bash
  curl -k -L -sS 'https://gift.dcodax.net/api/v1/provider-business-categories?lookup=true'
  ```
- [x] Verify gift category lookup with approved provider token:
  ```bash
  curl -k -L -sS \
    -H 'Authorization: Bearer <provider-token>' \
    'https://gift.dcodax.net/api/v1/gift-categories?lookup=true'
  ```
- [x] Provider token returned HTTP 403; document backend blocker.
- [x] Record that Items gift-category selection remains blocked until provider access is granted.

### Done When
- [x] Provider business category lookup status is documented.
- [x] Gift category provider-role access is documented.
- [x] Backend blocker is clearly listed because access failed.

---

## Phase 3: Provider Register DTO Refresh ✅

**Complexity:** Medium
**Risk:** Medium because signup UI changes.
**Why third:** Registration can break immediately because backend now requires `firstName` and `lastName`.

### Files
- `lib/features/auth/data/model/register_request_model.dart`
- `lib/features/auth/presentation/widgets/signup/signup_account_step.dart`
- `lib/features/auth/presentation/widgets/signup/signup_form_state.dart`
- `test/features/auth/provider_auth_flow_test.dart`
- `test/features/auth/auth_api_integration_test.dart`
- `assets/languages/en.json`
- `assets/languages/ar.json`

### Steps
- [x] Add/adjust RED tests for register JSON:
  - includes `firstName`
  - includes `lastName`
  - excludes `name`
  - excludes `autoAcceptOrders`
- [x] Replace signup single `userNameController` with:
  - `firstNameController`
  - `lastNameController`
- [x] Replace UI field `provider_user_name` with first-name and last-name fields.
- [x] Update `RegisterRequestModel` constructor and `toJson()`.
- [x] Update `SignupFormState.toRequest()`.
- [x] Remove register request dependency on automatic order acceptance.
- [x] Remove signup automatic order acceptance from the register submission path because Swagger no longer supports `autoAcceptOrders`.
- [x] Remove the signup automatic order acceptance control from step 3 until backend exposes a supported endpoint for that setting.
- [x] Run:
  ```bash
  fvm flutter test test/features/auth/provider_auth_flow_test.dart
  fvm flutter test test/features/auth/auth_api_integration_test.dart
  ```

### Done When
- [x] Signup submits `firstName` and `lastName`.
- [x] Signup request does not submit `name`.
- [x] Signup request does not submit `autoAcceptOrders`.
- [x] Auth tests pass.

---

## Phase 4: Business Info PATCH Cleanup ✅

**Complexity:** Medium
**Risk:** Medium-high because UI currently has unsupported fields.
**Why fourth:** Smaller than documents feature, but has visible UI impact.

### Files
- `lib/features/business_info/data/model/business_info_request_model.dart`
- `lib/features/business_info/data/model/business_info_model.dart`
- `lib/features/business_info/presentation/widgets/business/business_info_form.dart`
- `lib/features/business_info/presentation/widgets/business/fulfillment_methods_selector.dart`
- `test/features/business_info/business_info_api_integration_test.dart`
- `test/features/business_info/business_info_screen_test.dart`
- `assets/languages/en.json`
- `assets/languages/ar.json`

### Steps
- [x] Add/adjust RED test for Business Info PATCH JSON:
  - includes supported fields only
  - excludes `serviceArea`
  - excludes `headquarters`
  - excludes `website`
  - excludes `storeAddress`
  - excludes `businessHours`
  - excludes `autoAcceptOrders`
- [x] Remove unsupported fields from `BusinessInfoRequestModel.toJson()`.
- [x] Keep response model parsing tolerant for fields backend may still return.
- [x] Align `BusinessInfoForm` save path to supported fields only.
- [x] Remove unsupported editable sections:
  - Service Area
  - Headquarters
  - Website
  - Store Address
  - Business Hours
  - Automatic Order Acceptance
- [x] Run:
  ```bash
  fvm flutter test test/features/business_info/business_info_api_integration_test.dart
  fvm flutter test test/features/business_info/business_info_screen_test.dart
  ```

### Done When
- [x] Business Info PATCH body matches Swagger.
- [x] Unsupported fields cannot be sent.
- [x] Business Info tests pass.

---

## Phase 5: Provider Documents API Layer ✅

**Complexity:** Medium-large
**Risk:** Medium
**Why fifth:** New feature layer, but can be tested before UI.

### Files
- `lib/features/documents/data/model/document_model.dart`
- `lib/features/documents/data/model/document_submission_model.dart`
- `lib/features/documents/data/model/document_request_model.dart`
- `lib/features/documents/data/model/models.dart`
- `lib/features/documents/data/enum/document_status.dart`
- `lib/features/documents/data/repository/documents_repo.dart`
- `lib/features/documents/data/repository/documents_repo_impl.dart`
- `lib/features/documents/domain/service/documents_service.dart`
- `lib/features/documents/domain/service/documents_service_impl.dart`
- `lib/features/documents/domain/binding/documents_binding.dart`
- `lib/features/documents/presentation/controller/documents_controller.dart`
- `lib/core/helper/get_di.dart`
- `test/features/documents/documents_api_integration_test.dart`

### Steps
- [x] Add RED repo tests for:
  - `GET /provider/documents`
  - `GET /provider/documents/my`
  - `POST /provider/documents`
  - `PATCH /provider/documents/{id}`
- [x] Add document models:
  - `DocumentModel`
  - `DocumentSubmissionModel`
  - `SubmitDocumentRequestModel`
  - `DocumentStatus`
- [x] Keep update serialization in service because `fileUrl` is a single-field request; do not add a one-field wrapper model.
- [x] Add repo methods.
- [x] Add service parsing.
- [x] Add controller loading/submitting/updating states.
- [x] Register binding in `get_di.dart`.
- [x] Run:
  ```bash
  fvm flutter test test/features/documents/documents_api_integration_test.dart
  ```

### Done When
- [x] Documents API layer exists with full architecture.
- [x] Documents API integration tests pass.

---

## Phase 6: Document Upload Support ✅

**Complexity:** Large
**Risk:** Medium-high because current upload picker is image-only.
**Why sixth:** Needed before usable Documents UI, but should not block API layer.

### Files
- `pubspec.yaml`
- `pubspec.lock`
- `lib/features/uploads/data/enum/upload_folder.dart`
- `lib/features/uploads/data/model/upload_picker_item_model.dart`
- `lib/features/uploads/presentation/controller/uploads_controller.dart`
- `lib/features/uploads/presentation/widgets/upload_picker.dart`
- `lib/features/uploads/presentation/widgets/upload_picker_add_button.dart`
- `lib/features/uploads/presentation/widgets/upload_picker_preview.dart`
- `assets/languages/en.json`
- `assets/languages/ar.json`
- `test/features/uploads/uploads_picker_test.dart`
- `test/features/uploads/uploads_api_integration_test.dart`
- `test/features/items/items_screen_test.dart`

### Steps
- [x] Add `file_picker` to `pubspec.yaml` for provider document selection.
- [x] Keep existing image picker behavior intact for profile/items.
- [x] Add document file selection for `UploadFolder.providerDocuments`.
- [x] Add non-image preview:
  - file name
  - content type
  - document icon
- [x] Ensure upload still uses:
  - presigned URL
  - byte upload
  - complete upload
- [x] Run:
  ```bash
  fvm flutter test test/features/uploads/uploads_picker_test.dart
  ```

### Done When
- [x] Image upload picker tests still pass.
- [x] Document upload picker tests pass.

---

## Phase 7: Provider Documents UI And Settings Route ✅

**Complexity:** Large
**Risk:** Medium
**Why seventh:** UI depends on API layer and document upload support.

### Files
- `lib/features/documents/presentation/view/documents_screen.dart`
- `lib/features/documents/presentation/widgets/document_card.dart`
- `lib/features/documents/presentation/widgets/document_status_badge.dart`
- `lib/features/documents/presentation/widgets/document_upload_sheet.dart`
- `lib/features/documents/presentation/widgets/documents_list_view.dart`
- `lib/features/settings/data/model/settings_data.dart`
- `lib/features/settings/presentation/view/settings_screen.dart`
- `test/features/documents/documents_screen_test.dart`
- `test/features/settings/settings_screen_test.dart`
- `assets/languages/en.json`
- `assets/languages/ar.json`

### Steps
- [x] Add RED architecture, loading, empty, status, submit, re-upload, and Settings route tests.
- [x] Build `DocumentsScreen`.
- [x] Add shimmer initial loading state.
- [x] Add empty state.
- [x] Add required/optional document cards.
- [x] Add submitted statuses:
  - `PENDING`
  - `APPROVED`
  - `REJECTED`
- [x] Add upload/re-upload sheet.
- [x] Wire upload result to:
  - submit document
  - update existing submission
- [x] Add Settings tile:
  - id: `documents`
  - title: `provider_documents`
  - route: `DocumentsScreen`
- [x] Run:
  ```bash
  fvm flutter test test/features/documents/documents_screen_test.dart
  fvm flutter test test/features/settings/settings_screen_test.dart
  ```

### Done When
- [x] Provider can open Documents from Settings.
- [x] Provider can submit/re-upload document through UI path.
- [x] Documents and Settings tests pass.

---

## Phase 8: Docs, Handoff, Full Verification ✅

**Complexity:** Small
**Risk:** Low
**Why last:** Documentation should reflect final implemented behavior.

### Files
- `docs/api/auth_flow.md`
- `docs/api/items_api.md`
- `docs/api/settings_api.md`
- `docs/api/uploads_api.md`
- `docs/api/provider_documents_api.md`
- `.agent/memory/learning_log.md`
- `.agent/memory/handoffs/2026-07-11-provider-api-contract-refresh.md`

### Steps
- [x] Update API docs for category route migration.
- [x] Update auth docs for `firstName`/`lastName`.
- [x] Update settings/business-info docs for removed PATCH fields.
- [x] Create provider documents API doc.
- [x] Update uploads docs for document files.
- [x] Add learning-log entry.
- [x] Write final handoff.
- [x] Run:
  ```bash
  dart format --page-width 110 <changed-dart-files>
  fvm flutter analyze
  fvm flutter test
  ```

### Done When
- [x] Docs match implementation.
- [x] Analyzer passes.
- [x] Full test suite passes.
- [x] Handoff exists.

---

## Recommended Start

Start with **Phase 1**. It is the smallest, has no UI, and unblocks category dropdown failures.

## Backend Clarification Needed

- [x] Re-check current Swagger access on 2026-07-11; route is still admin-only.
- [ ] Backend must grant provider lookup access or expose a provider-safe gift-category endpoint.
