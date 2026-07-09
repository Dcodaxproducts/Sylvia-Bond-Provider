# Checklist: provider-api-contract-refresh-20260709

> **Status:** 0/8 phases done
> **Execution order:** Simple-first. Finish one phase, run its verification, then move forward.
> **Pattern:** Backend Swagger changed category lookup routes, provider register DTO, business-info PATCH DTO, and added provider documents APIs.
> **Correct pattern:** Repos call base list routes with `lookup=true`; request models serialize only Swagger-supported fields; documents own a separate feature layer.

---

## Phase 1: Category Lookup Route Migration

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
- [ ] Update tests to expect `Endpoints.providerBusinessCategories` with `{'lookup': 'true'}`.
- [ ] Update tests to expect `Endpoints.giftCategories` with `{'lookup': 'true'}`.
- [ ] Run category/items tests and confirm RED failures from old `/lookup` endpoints.
- [ ] Replace stale endpoint constants:
  - `providerBusinessCategoriesLookup` -> `providerBusinessCategories`
  - `giftCategoriesLookup` -> `giftCategories`
- [ ] Add provider document endpoint constants for later phases:
  - `providerDocuments`
  - `providerDocumentsMy`
- [ ] Update category repo/service to call `/provider-business-categories?lookup=true`.
- [ ] Update item gift category repo/service to call `/gift-categories?lookup=true`.
- [ ] Run:
  ```bash
  fvm flutter test test/features/categories/category_api_integration_test.dart
  fvm flutter test test/features/items/items_api_integration_test.dart
  ```

### Done When
- [ ] Old `/lookup` endpoint constants are gone from active code.
- [ ] Category and item API tests pass.

---

## Phase 2: Live Access Check For Gift Categories

**Complexity:** Small
**Risk:** Medium because backend permission may block provider role.
**Why second:** It decides whether Add Item category dropdown can keep using gift categories.

### Files
- `docs/api/provider_api_contract_2026_07_09.md`
- `.agent/memory/handoffs/2026-07-09-provider-api-contract-refresh.md`

### Steps
- [ ] Verify public provider business category lookup:
  ```bash
  curl -k -L -sS 'https://gift.dcodax.net/api/v1/provider-business-categories?lookup=true'
  ```
- [ ] Verify gift category lookup with approved provider token:
  ```bash
  curl -k -L -sS \
    -H 'Authorization: Bearer <provider-token>' \
    'https://gift.dcodax.net/api/v1/gift-categories?lookup=true'
  ```
- [ ] If provider token returns `401` or `403`, document backend blocker.
- [ ] If provider token succeeds, document that Items can keep gift categories.

### Done When
- [ ] Provider business category lookup status is documented.
- [ ] Gift category provider-role access is documented.
- [ ] Backend blocker is clearly listed if access fails.

---

## Phase 3: Provider Register DTO Refresh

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
- [ ] Add/adjust RED tests for register JSON:
  - includes `firstName`
  - includes `lastName`
  - excludes `name`
  - excludes `autoAcceptOrders`
- [ ] Replace signup single `userNameController` with:
  - `firstNameController`
  - `lastNameController`
- [ ] Replace UI field `provider_user_name` with first-name and last-name fields.
- [ ] Update `RegisterRequestModel` constructor and `toJson()`.
- [ ] Update `SignupFormState.toRequest()`.
- [ ] Remove register request dependency on automatic order acceptance.
- [ ] Remove signup automatic order acceptance from the register submission path because Swagger no longer supports `autoAcceptOrders`.
- [ ] Remove the signup automatic order acceptance control from step 3 until backend exposes a supported endpoint for that setting.
- [ ] Run:
  ```bash
  fvm flutter test test/features/auth/provider_auth_flow_test.dart
  fvm flutter test test/features/auth/auth_api_integration_test.dart
  ```

### Done When
- [ ] Signup submits `firstName` and `lastName`.
- [ ] Signup request does not submit `name`.
- [ ] Signup request does not submit `autoAcceptOrders`.
- [ ] Auth tests pass.

---

## Phase 4: Business Info PATCH Cleanup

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
- [ ] Add/adjust RED test for Business Info PATCH JSON:
  - includes supported fields only
  - excludes `serviceArea`
  - excludes `headquarters`
  - excludes `website`
  - excludes `storeAddress`
  - excludes `businessHours`
  - excludes `autoAcceptOrders`
- [ ] Remove unsupported fields from `BusinessInfoRequestModel.toJson()`.
- [ ] Keep response model parsing tolerant for fields backend may still return.
- [ ] Align `BusinessInfoForm` save path to supported fields only.
- [ ] Remove or make non-editable unsupported sections:
  - Service Area
  - Headquarters
  - Website
  - Store Address
  - Business Hours
  - Automatic Order Acceptance
- [ ] Run:
  ```bash
  fvm flutter test test/features/business_info/business_info_api_integration_test.dart
  fvm flutter test test/features/business_info/business_info_screen_test.dart
  ```

### Done When
- [ ] Business Info PATCH body matches Swagger.
- [ ] Unsupported fields cannot be sent.
- [ ] Business Info tests pass.

---

## Phase 5: Provider Documents API Layer

**Complexity:** Medium-large
**Risk:** Medium
**Why fifth:** New feature layer, but can be tested before UI.

### Files
- `lib/features/documents/data/model/document_model.dart`
- `lib/features/documents/data/model/document_submission_model.dart`
- `lib/features/documents/data/model/document_request_model.dart`
- `lib/features/documents/data/model/models.dart`
- `lib/features/documents/data/repository/documents_repo.dart`
- `lib/features/documents/data/repository/documents_repo_impl.dart`
- `lib/features/documents/domain/service/documents_service.dart`
- `lib/features/documents/domain/service/documents_service_impl.dart`
- `lib/features/documents/domain/binding/documents_binding.dart`
- `lib/features/documents/presentation/controller/documents_controller.dart`
- `lib/core/helper/get_di.dart`
- `test/features/documents/documents_api_integration_test.dart`

### Steps
- [ ] Add RED repo tests for:
  - `GET /provider/documents`
  - `GET /provider/documents/my`
  - `POST /provider/documents`
  - `PATCH /provider/documents/{id}`
- [ ] Add document models:
  - `DocumentModel`
  - `DocumentSubmissionModel`
  - `SubmitDocumentRequestModel`
  - `UpdateDocumentRequestModel`
- [ ] Add repo methods.
- [ ] Add service parsing.
- [ ] Add controller loading/submitting/updating states.
- [ ] Register binding in `get_di.dart`.
- [ ] Run:
  ```bash
  fvm flutter test test/features/documents/documents_api_integration_test.dart
  ```

### Done When
- [ ] Documents API layer exists with full architecture.
- [ ] Documents API integration tests pass.

---

## Phase 6: Document Upload Support

**Complexity:** Large
**Risk:** Medium-high because current upload picker is image-only.
**Why sixth:** Needed before usable Documents UI, but should not block API layer.

### Files
- `pubspec.yaml`
- `pubspec.lock`
- `lib/features/uploads/presentation/widgets/upload_picker.dart`
- `lib/features/uploads/data/model/upload_file_model.dart`
- `test/features/uploads/uploads_picker_test.dart`
- `test/features/documents/documents_screen_test.dart`

### Steps
- [ ] Add `file_picker` to `pubspec.yaml` for provider document selection.
- [ ] Keep existing image picker behavior intact for profile/items.
- [ ] Add document file selection for `UploadFolder.providerDocuments`.
- [ ] Add non-image preview:
  - file name
  - content type
  - document icon
- [ ] Ensure upload still uses:
  - presigned URL
  - byte upload
  - complete upload
- [ ] Run:
  ```bash
  fvm flutter test test/features/uploads/uploads_picker_test.dart
  ```

### Done When
- [ ] Image upload picker tests still pass.
- [ ] Document upload picker tests pass.

---

## Phase 7: Provider Documents UI And Settings Route

**Complexity:** Large
**Risk:** Medium
**Why seventh:** UI depends on API layer and document upload support.

### Files
- `lib/features/documents/presentation/view/documents_screen.dart`
- `lib/features/documents/presentation/widgets/document_card.dart`
- `lib/features/documents/presentation/widgets/document_upload_sheet.dart`
- `lib/features/settings/data/model/settings_data.dart`
- `lib/features/settings/presentation/view/settings_screen.dart`
- `test/features/documents/documents_screen_test.dart`
- `test/features/settings/settings_screen_test.dart`
- `assets/languages/en.json`
- `assets/languages/ar.json`

### Steps
- [ ] Build `DocumentsScreen`.
- [ ] Add shimmer initial loading state.
- [ ] Add empty state.
- [ ] Add required/optional document cards.
- [ ] Add submitted statuses:
  - `PENDING`
  - `APPROVED`
  - `REJECTED`
- [ ] Add upload/re-upload sheet.
- [ ] Wire upload result to:
  - submit document
  - update existing submission
- [ ] Add Settings tile:
  - id: `documents`
  - title: `provider_documents`
  - route: `DocumentsScreen`
- [ ] Run:
  ```bash
  fvm flutter test test/features/documents/documents_screen_test.dart
  fvm flutter test test/features/settings/settings_screen_test.dart
  ```

### Done When
- [ ] Provider can open Documents from Settings.
- [ ] Provider can submit/re-upload document through UI path.
- [ ] Documents and Settings tests pass.

---

## Phase 8: Docs, Handoff, Full Verification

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
- `.agent/memory/handoffs/2026-07-09-provider-api-contract-refresh.md`

### Steps
- [ ] Update API docs for category route migration.
- [ ] Update auth docs for `firstName`/`lastName`.
- [ ] Update settings/business-info docs for removed PATCH fields.
- [ ] Create provider documents API doc.
- [ ] Update uploads docs for document files.
- [ ] Add learning-log entry.
- [ ] Write final handoff.
- [ ] Run:
  ```bash
  dart format --page-width 110 <changed-dart-files>
  fvm flutter analyze
  fvm flutter test
  ```

### Done When
- [ ] Docs match implementation.
- [ ] Analyzer passes.
- [ ] Full test suite passes.
- [ ] Handoff exists.

---

## Recommended Start

Start with **Phase 1**. It is the smallest, has no UI, and unblocks category dropdown failures.

## Backend Clarification Needed

- [ ] Confirm provider role access for `GET /api/v1/gift-categories?lookup=true`.
