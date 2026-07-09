# Provider API Contract Refresh Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Update the provider app to match the 2026-07-09 backend Swagger contract for category lookups, provider registration, business info updates, and new provider document APIs.

**Architecture:** Keep the existing `data/domain/presentation` ownership per feature. Repositories remain API-only and call `Endpoints`; services parse response/request models; controllers expose plain UI state. Settings stays a navigation hub and routes to the new `documents` feature instead of owning document APIs.

**Tech Stack:** Flutter/FVM 3.41.9, GetX, `ApiClient`/`ApiResult`, existing Uploads feature, Swagger source `https://gift.dcodax.net/docs-json`.

---

## Verified Backend Changes

Source checked on **2026-07-09** from `https://gift.dcodax.net/docs-json` and live endpoint probes.

### Removed `/lookup` Routes

| Old route | Current result | New route |
|---|---:|---|
| `GET /api/v1/provider-business-categories/lookup?limit=5` | 404 | `GET /api/v1/provider-business-categories?lookup=true` |
| `GET /api/v1/gift-categories/lookup?limit=5` | 404 | `GET /api/v1/gift-categories?lookup=true` |

### Category Lookup Query Contract

`GET /api/v1/provider-business-categories`

```json
{
  "lookup": true
}
```

When `lookup=true`, backend returns only dropdown pairs:

```json
[
  { "id": "cmr3fwr060004hwchpwtez7sj", "name": "Experiences" },
  { "id": "cmr3fwqug0003hwchf2yd6n2q", "name": "Florist" }
]
```

`GET /api/v1/gift-categories?lookup=true` is documented with `bearer` security and admin/gift-category permission. It must be live-verified with a provider token before relying on it for Add Item.

### Provider Register DTO Changed

`RegisterProviderDto` now requires:

```json
{
  "email": "string",
  "password": "string",
  "firstName": "string",
  "lastName": "string",
  "businessName": "string",
  "businessCategoryId": "string",
  "businessAddress": "string"
}
```

Optional supported fields:

```json
{
  "phone": "string",
  "referralCode": "string",
  "taxId": "string",
  "location": { "lat": 31.5, "lng": 74.3 },
  "fulfillmentMethods": ["PICKUP", "DELIVERY"]
}
```

Removed from API request:

```json
{
  "name": "string",
  "autoAcceptOrders": true
}
```

### Business Info PATCH DTO Changed

`UpdateProviderBusinessInfoDto` now supports only:

```json
{
  "businessName": "Global Logistics Solutions",
  "legalName": "Global Logistics Solutions LLC",
  "taxId": "XX-XXXXXXX",
  "businessCategoryId": "category_id",
  "email": "ops@globallogistics.com",
  "phone": "+1 (555) 012-3456",
  "businessAddress": "123 Main Street",
  "fulfillmentMethods": ["PICKUP", "DELIVERY"]
}
```

Removed from PATCH body:

```json
{
  "serviceArea": "string",
  "headquarters": "string",
  "website": "string",
  "storeAddress": {},
  "businessHours": [],
  "autoAcceptOrders": false
}
```

### New Provider Documents APIs

| Method | Route | Purpose |
|---|---|---|
| `GET` | `/api/v1/provider/documents` | Active document definitions provider must submit |
| `GET` | `/api/v1/provider/documents/my` | Required/optional docs with provider submission status |
| `POST` | `/api/v1/provider/documents` | Submit `documentId` + uploaded `fileUrl` |
| `PATCH` | `/api/v1/provider/documents/{id}` | Re-upload existing submission with new `fileUrl` |

Submit body:

```json
{
  "documentId": "document_id",
  "fileUrl": "provider-documents/abc123-business-license.pdf"
}
```

Update body:

```json
{
  "fileUrl": "provider-documents/updated-license.pdf"
}
```

---

## Affected Current Code

### Endpoint Constants

Modify: `lib/core/utils/endpoints.dart`

Current stale constants:

```dart
static const String providerBusinessCategoriesLookup = 'api/v1/provider-business-categories/lookup';
static const String giftCategoriesLookup = 'api/v1/gift-categories/lookup';
```

Required direction:

```dart
static const String providerBusinessCategories = 'api/v1/provider-business-categories';
static const String giftCategories = 'api/v1/gift-categories';
static const String providerDocuments = 'api/v1/provider/documents';
static const String providerDocumentsMy = 'api/v1/provider/documents/my';
```

### Categories Feature

Affected:

- `lib/features/categories/data/model/business_category_query_model.dart`
- `lib/features/categories/data/repository/category_repo_impl.dart`
- `lib/features/categories/domain/service/category_service_impl.dart`
- `lib/features/categories/presentation/controller/category_controller.dart`
- `test/features/categories/category_api_integration_test.dart`

Current issue:

```dart
await apiClient.get(Endpoints.providerBusinessCategoriesLookup, queryParams: queryParams);
```

Required behavior:

```dart
await apiClient.get(
  Endpoints.providerBusinessCategories,
  queryParams: <String, String>{'lookup': 'true'},
);
```

### Items Feature

Affected:

- `lib/features/items/data/repository/items_repo_impl.dart`
- `lib/features/items/domain/service/items_service_impl.dart`
- `lib/features/items/presentation/mixin/item_categories_mixin.dart`
- `lib/features/items/presentation/widgets/form/item_category_picker.dart`
- `test/features/items/items_api_integration_test.dart`
- `test/features/items/items_screen_test.dart`

Current issue:

```dart
await apiClient.get(Endpoints.giftCategoriesLookup, queryParams: <String, String>{'limit': '50'});
```

Required route change:

```dart
await apiClient.get(
  Endpoints.giftCategories,
  queryParams: <String, String>{'lookup': 'true'},
);
```

Live risk:

`GET /api/v1/gift-categories?lookup=true` is Swagger-protected for admin roles. If provider token receives 401/403, Add Item category dropdown cannot be production-ready until backend exposes a provider-readable gift category lookup or confirms provider role access.

### Auth Signup

Affected:

- `lib/features/auth/data/model/register_request_model.dart`
- `lib/features/auth/presentation/widgets/signup/signup_account_step.dart`
- `lib/features/auth/presentation/widgets/signup/signup_form_state.dart`
- `test/features/auth/provider_auth_flow_test.dart`
- `test/features/auth/auth_api_integration_test.dart`

Current issue:

```dart
RegisterRequestModel(
  name: userNameController.text.trim(),
  autoAcceptOrders: automaticAcceptance.value,
)
```

Required direction:

```dart
RegisterRequestModel(
  firstName: firstNameController.text.trim(),
  lastName: lastNameController.text.trim(),
)
```

UI impact:

- Replace the single `provider_user_name` field with first name and last name fields, or split the field before submit.
- Preferred production path: add separate first/last fields because both are required by backend.
- Remove `autoAcceptOrders` from register request serialization.
- Remove the automatic order acceptance switch from signup step 3 until backend exposes a supported endpoint for that setting.

### Business Info

Affected:

- `lib/features/business_info/data/model/business_info_request_model.dart`
- `lib/features/business_info/data/model/business_info_model.dart`
- `lib/features/business_info/presentation/widgets/business/business_info_form.dart`
- `lib/features/business_info/presentation/widgets/business/fulfillment_methods_selector.dart`
- `test/features/business_info/business_info_api_integration_test.dart`
- `test/features/business_info/business_info_screen_test.dart`

Current issue:

```dart
if (_hasValue(serviceArea)) 'serviceArea': serviceArea,
if (_hasValue(headquarters)) 'headquarters': headquarters,
if (_hasValue(website)) 'website': website,
if (storeAddress != null) 'storeAddress': storeAddress!.toJson(),
if (businessHours != null) 'businessHours': businessHours!.map(...).toList(),
if (autoAcceptOrders != null) 'autoAcceptOrders': autoAcceptOrders,
```

Required behavior:

```dart
return <String, dynamic>{
  if (_hasValue(businessName)) 'businessName': businessName,
  if (_hasValue(legalName)) 'legalName': legalName,
  if (_hasValue(taxId)) 'taxId': taxId,
  if (_hasValue(businessCategoryId)) 'businessCategoryId': businessCategoryId,
  if (_hasValue(email)) 'email': email,
  if (_hasValue(phone)) 'phone': phone,
  if (_hasValue(businessAddress)) 'businessAddress': businessAddress,
  if (fulfillmentMethods != null) 'fulfillmentMethods': fulfillmentMethods,
};
```

UI impact:

- Remove or make non-editable these unsupported sections on the save path:
  - Service Area
  - Headquarters
  - Website
  - Store Address grid
  - Business Hours
  - Automatic Order Acceptance
- Keep only backend-supported editable fields in the PATCH form.
- If product still requires removed fields visually, they need a backend endpoint before they can be editable.

### Uploads

Affected:

- `lib/features/uploads/presentation/widgets/upload_picker.dart`
- `lib/features/uploads/data/model/upload_file_model.dart`
- `lib/features/uploads/data/enum/upload_folder.dart`
- `pubspec.yaml`
- `pubspec.lock`

Current limitation:

`UploadPicker` uses `image_picker` and renders every preview with `Image.memory`. Provider documents need PDF/document uploads too.

Required direction:

- Keep `UploadFolder.providerDocuments`.
- Add `file_picker` for document-capable selection.
- Render non-image document previews with file name/content type instead of `Image.memory`.
- Preserve existing image upload behavior for Items/Profile.

### New Documents Feature

Create feature: `lib/features/documents/`

Required files:

```text
lib/features/documents/data/model/document_model.dart
lib/features/documents/data/model/document_submission_model.dart
lib/features/documents/data/model/document_request_model.dart
lib/features/documents/data/model/models.dart
lib/features/documents/data/repository/documents_repo.dart
lib/features/documents/data/repository/documents_repo_impl.dart
lib/features/documents/domain/service/documents_service.dart
lib/features/documents/domain/service/documents_service_impl.dart
lib/features/documents/domain/binding/documents_binding.dart
lib/features/documents/presentation/controller/documents_controller.dart
lib/features/documents/presentation/view/documents_screen.dart
lib/features/documents/presentation/widgets/document_card.dart
lib/features/documents/presentation/widgets/document_upload_sheet.dart
```

Settings entry:

- Add `documents` tile under Account or Business section.
- Route from `SettingsScreen._openItem()` to `DocumentsScreen`.
- Register `DocumentsBinding` in `get_di.dart`.

---

## Implementation Tasks

### Task 1: Contract Tests for Endpoint Changes

**Files:**
- Modify: `test/features/categories/category_api_integration_test.dart`
- Modify: `test/features/items/items_api_integration_test.dart`

- [ ] **Step 1: Update category endpoint RED test**

Expected test assertion:

```dart
expect(apiClient.lastGetUrl, Endpoints.providerBusinessCategories);
expect(apiClient.lastQueryParams, <String, String>{'lookup': 'true'});
```

Run:

```bash
fvm flutter test test/features/categories/category_api_integration_test.dart
```

Expected before implementation: fails because code uses `Endpoints.providerBusinessCategoriesLookup`.

- [ ] **Step 2: Update gift category endpoint RED test**

Expected test assertion:

```dart
expect(apiClient.getRequests, contains(
  const _GetRequest(Endpoints.giftCategories, <String, String>{'lookup': 'true'}),
));
```

Run:

```bash
fvm flutter test test/features/items/items_api_integration_test.dart --plain-name "repo calls provider inventory endpoints with primitive maps only"
```

Expected before implementation: fails because code uses `Endpoints.giftCategoriesLookup`.

### Task 2: Endpoint Constants and Query Models

**Files:**
- Modify: `lib/core/utils/endpoints.dart`
- Modify: `lib/features/categories/data/model/business_category_query_model.dart`
- Modify: `lib/features/categories/data/repository/category_repo_impl.dart`
- Modify: `lib/features/categories/domain/service/category_service_impl.dart`
- Modify: `lib/features/items/data/repository/items_repo_impl.dart`
- Modify: `lib/features/items/domain/service/items_service_impl.dart`

- [ ] **Step 1: Replace stale endpoint constants**

Use:

```dart
static const String providerBusinessCategories = 'api/v1/provider-business-categories';
static const String giftCategories = 'api/v1/gift-categories';
static const String providerDocuments = 'api/v1/provider/documents';
static const String providerDocumentsMy = 'api/v1/provider/documents/my';
```

- [ ] **Step 2: Add lookup query serialization**

Use this query behavior for dropdowns:

```dart
const Map<String, String> lookupQuery = <String, String>{'lookup': 'true'};
```

Provider business category service should call repo with only lookup query for dropdown use.

- [ ] **Step 3: Update Items gift category lookup**

`ItemsServiceImpl.getGiftCategories()` should call:

```dart
itemsRepo.getGiftCategories(<String, String>{'lookup': 'true'});
```

- [ ] **Step 4: Run endpoint tests**

```bash
fvm flutter test test/features/categories/category_api_integration_test.dart
fvm flutter test test/features/items/items_api_integration_test.dart
```

Expected after implementation: both pass.

### Task 3: Live Verify Gift Category Access with Provider Token

**Files:**
- Create or update: `docs/api/provider_api_contract_2026_07_09.md`

- [ ] **Step 1: Verify provider-business-categories public route**

Run:

```bash
curl -k -L -sS 'https://gift.dcodax.net/api/v1/provider-business-categories?lookup=true'
```

Expected: `success=true`, `data` is list of `{id,name}`.

- [ ] **Step 2: Verify gift-categories with an approved provider token**

Run with current provider token from app/session tooling:

```bash
curl -k -L -sS \
  -H 'Authorization: Bearer <provider-token>' \
  'https://gift.dcodax.net/api/v1/gift-categories?lookup=true'
```

Expected success path: `success=true`, `data` is list of `{id,name}`.

Blocked path: `401` or `403` means backend must expose provider-readable gift categories before Add Item category dropdown can work in production.

### Task 4: Provider Register DTO Refresh

**Files:**
- Modify: `lib/features/auth/data/model/register_request_model.dart`
- Modify: `lib/features/auth/presentation/widgets/signup/signup_account_step.dart`
- Modify: `lib/features/auth/presentation/widgets/signup/signup_form_state.dart`
- Modify: `test/features/auth/provider_auth_flow_test.dart`
- Modify: `test/features/auth/auth_api_integration_test.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`

- [ ] **Step 1: Write RED serialization test**

Expected register JSON:

```dart
expect(request.toJson(), <String, dynamic>{
  'email': 'provider@example.com',
  'password': 'password123',
  'businessName': 'Global Logistics Solutions',
  'businessCategoryId': 'category-1',
  'businessAddress': '21 Market Street',
  'firstName': 'Shafique',
  'lastName': 'QA',
  'phone': '+15551234567',
  'taxId': 'TAX-123',
  'fulfillmentMethods': <String>['PICKUP', 'DELIVERY'],
});
expect(request.toJson(), isNot(containsPair('name', anything)));
expect(request.toJson(), isNot(containsPair('autoAcceptOrders', anything)));
```

Run:

```bash
fvm flutter test test/features/auth/auth_api_integration_test.dart
```

Expected before implementation: fails because request still serializes `name`/`autoAcceptOrders` and lacks required first/last names.

- [ ] **Step 2: Update signup UI fields**

Replace single user-name field with:

```dart
CustomTextField(
  controller: formState.firstNameController,
  labelText: 'first_name'.tr,
  validator: (String? value) => AppFormValidator.required(value, fieldKey: 'first_name'),
)
CustomTextField(
  controller: formState.lastNameController,
  labelText: 'last_name'.tr,
  validator: (String? value) => AppFormValidator.required(value, fieldKey: 'last_name'),
)
```

- [ ] **Step 3: Update `RegisterRequestModel`**

Model should expose `firstName` and `lastName` as required request fields. Remove `name` and `autoAcceptOrders` from `toJson()`.

- [ ] **Step 4: Update signup form state**

`SignupFormState.toRequest()` should pass:

```dart
firstName: firstNameController.text.trim(),
lastName: lastNameController.text.trim(),
```

- [ ] **Step 5: Remove unsupported auto-acceptance from signup submit**

Remove API serialization. Remove the switch from signup if no backend endpoint supports it.

- [ ] **Step 6: Run auth tests**

```bash
fvm flutter test test/features/auth/provider_auth_flow_test.dart
fvm flutter test test/features/auth/auth_api_integration_test.dart
```

Expected after implementation: both pass.

### Task 5: Business Info PATCH Contract Cleanup

**Files:**
- Modify: `lib/features/business_info/data/model/business_info_request_model.dart`
- Modify: `lib/features/business_info/data/model/business_info_model.dart`
- Modify: `lib/features/business_info/presentation/widgets/business/business_info_form.dart`
- Modify: `lib/features/business_info/presentation/widgets/business/fulfillment_methods_selector.dart`
- Modify: `test/features/business_info/business_info_api_integration_test.dart`
- Modify: `test/features/business_info/business_info_screen_test.dart`

- [ ] **Step 1: Write RED request serialization test**

Expected `BusinessInfoRequestModel.toJson()`:

```dart
expect(request.toJson(), <String, dynamic>{
  'businessName': 'Updated QA Store',
  'legalName': 'Updated QA LLC',
  'taxId': 'TAX-456',
  'businessCategoryId': 'category-2',
  'email': 'ops@example.com',
  'phone': '+15550001111',
  'businessAddress': '99 Market Street',
  'fulfillmentMethods': <String>['PICKUP'],
});
expect(request.toJson(), isNot(containsPair('serviceArea', anything)));
expect(request.toJson(), isNot(containsPair('headquarters', anything)));
expect(request.toJson(), isNot(containsPair('website', anything)));
expect(request.toJson(), isNot(containsPair('storeAddress', anything)));
expect(request.toJson(), isNot(containsPair('businessHours', anything)));
expect(request.toJson(), isNot(containsPair('autoAcceptOrders', anything)));
```

- [ ] **Step 2: Remove unsupported request fields**

Keep response parsing tolerant, but remove unsupported fields from `BusinessInfoRequestModel`.

- [ ] **Step 3: Align UI with supported fields**

Save path should collect only:

```text
businessName
legalName
taxId
businessCategoryId
email
phone
businessAddress
fulfillmentMethods
```

Remove or make read-only unsupported sections:

```text
serviceArea
headquarters
website
storeAddress
businessHours
autoAcceptOrders
```

- [ ] **Step 4: Run business info tests**

```bash
fvm flutter test test/features/business_info/business_info_api_integration_test.dart
fvm flutter test test/features/business_info/business_info_screen_test.dart
```

Expected after implementation: both pass.

### Task 6: Documents API Layer

**Files:**
- Create: `lib/features/documents/data/model/document_model.dart`
- Create: `lib/features/documents/data/model/document_submission_model.dart`
- Create: `lib/features/documents/data/model/document_request_model.dart`
- Create: `lib/features/documents/data/model/models.dart`
- Create: `lib/features/documents/data/repository/documents_repo.dart`
- Create: `lib/features/documents/data/repository/documents_repo_impl.dart`
- Create: `lib/features/documents/domain/service/documents_service.dart`
- Create: `lib/features/documents/domain/service/documents_service_impl.dart`
- Create: `lib/features/documents/domain/binding/documents_binding.dart`
- Create: `lib/features/documents/presentation/controller/documents_controller.dart`
- Modify: `lib/core/helper/get_di.dart`
- Test: `test/features/documents/documents_api_integration_test.dart`

- [ ] **Step 1: Write RED repo endpoint test**

Expected calls:

```dart
await repo.getDocumentDefinitions();
await repo.getMyDocuments();
await repo.submitDocument(<String, dynamic>{'documentId': 'doc-1', 'fileUrl': 'provider-documents/license.pdf'});
await repo.updateDocument('submission-1', <String, dynamic>{'fileUrl': 'provider-documents/license-v2.pdf'});
```

Expected URLs:

```dart
Endpoints.providerDocuments
Endpoints.providerDocumentsMy
Endpoints.providerDocuments
'${Endpoints.providerDocuments}/submission-1'
```

- [ ] **Step 2: Create focused models**

Model responsibilities:

```text
DocumentModel: id, name, isRequired, isActive, isSubmitted, submission
DocumentSubmissionModel: id, fileUrl, status, createdAt, updatedAt
SubmitDocumentRequestModel: documentId, fileUrl
UpdateDocumentRequestModel: fileUrl
```

- [ ] **Step 3: Create repo/service/controller**

Layer flow:

```text
DocumentsController -> DocumentsService -> DocumentsRepo -> ApiClient
```

Service methods:

```dart
Future<List<DocumentModel>> getDocumentDefinitions();
Future<List<DocumentModel>> getMyDocuments();
Future<DocumentModel?> submitDocument(SubmitDocumentRequestModel request);
Future<DocumentModel?> updateDocument({required String id, required UpdateDocumentRequestModel request});
```

- [ ] **Step 4: Run documents API tests**

```bash
fvm flutter test test/features/documents/documents_api_integration_test.dart
```

Expected after implementation: pass.

### Task 7: Document Upload UI

**Files:**
- Modify: `pubspec.yaml`
- Modify: `pubspec.lock`
- Modify: `lib/features/uploads/presentation/widgets/upload_picker.dart`
- Create: `lib/features/documents/presentation/view/documents_screen.dart`
- Create: `lib/features/documents/presentation/widgets/document_card.dart`
- Create: `lib/features/documents/presentation/widgets/document_upload_sheet.dart`
- Modify: `assets/languages/en.json`
- Modify: `assets/languages/ar.json`
- Test: `test/features/documents/documents_screen_test.dart`

- [ ] **Step 1: Add document picker support**

Add `file_picker` dependency if document/PDF selection is required. Use `UploadFolder.providerDocuments`.

Supported file preview behavior:

```text
image/* -> existing image preview
application/pdf -> document icon + file name
other accepted document types -> document icon + file name
```

- [ ] **Step 2: Build `DocumentsScreen`**

Screen behavior:

```text
initial loading -> shimmer
empty definitions -> empty state
document submitted -> status badge PENDING/APPROVED/REJECTED
missing required doc -> upload action
submitted doc -> re-upload action
```

- [ ] **Step 3: Submit flow**

Upload first:

```text
UploadsController.uploadFile(folder: providerDocuments)
```

Then submit:

```dart
DocumentsController.submitDocument(
  SubmitDocumentRequestModel(documentId: document.id, fileUrl: uploadedUrl),
)
```

For existing submission:

```dart
DocumentsController.updateDocument(
  id: document.submission!.id,
  request: UpdateDocumentRequestModel(fileUrl: uploadedUrl),
)
```

- [ ] **Step 4: Run document screen tests**

```bash
fvm flutter test test/features/documents/documents_screen_test.dart
```

Expected after implementation: pass.

### Task 8: Settings Entry and Navigation

**Files:**
- Modify: `lib/features/settings/data/model/settings_data.dart`
- Modify: `lib/features/settings/presentation/view/settings_screen.dart`
- Modify: `test/features/settings/settings_screen_test.dart`

- [ ] **Step 1: Add Documents tile**

Add a settings item:

```dart
ItemModel(
  id: 'documents',
  titleKey: 'provider_documents',
  subtitleKey: 'provider_documents_subtitle',
  icon: Iconsax.document_text,
)
```

- [ ] **Step 2: Route tile**

In `_openItem`:

```dart
case 'documents':
  AppNav.push(const DocumentsScreen());
  break;
```

- [ ] **Step 3: Run settings test**

```bash
fvm flutter test test/features/settings/settings_screen_test.dart
```

Expected after implementation: pass.

### Task 9: Docs and Production Contract Updates

**Files:**
- Modify: `docs/api/auth_flow.md`
- Modify: `docs/api/items_api.md`
- Modify: `docs/api/settings_api.md`
- Modify: `docs/api/uploads_api.md`
- Create: `docs/api/provider_documents_api.md`
- Modify: `.agent/memory/learning_log.md`
- Create: `.agent/memory/handoffs/2026-07-09-provider-api-contract-refresh.md`

- [ ] **Step 1: Update API docs**

Document:

```text
category lookups use base route + lookup=true
register requires firstName/lastName
business info PATCH removed extra fields
provider documents endpoints and upload folder
gift category provider-access verification result
```

- [ ] **Step 2: Add learning log**

Learning:

```text
Backend lookup APIs moved to base list routes with lookup=true; never assume /lookup suffix exists after Swagger changes.
```

### Task 10: Final Verification

**Files:** all touched files.

- [ ] **Step 1: Format changed Dart files**

```bash
dart format --page-width 110 <changed-dart-files>
```

- [ ] **Step 2: Analyze**

```bash
fvm flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 3: Run affected tests**

```bash
fvm flutter test test/features/categories/category_api_integration_test.dart
fvm flutter test test/features/items/items_api_integration_test.dart
fvm flutter test test/features/auth/provider_auth_flow_test.dart
fvm flutter test test/features/auth/auth_api_integration_test.dart
fvm flutter test test/features/business_info/business_info_api_integration_test.dart
fvm flutter test test/features/business_info/business_info_screen_test.dart
fvm flutter test test/features/documents/documents_api_integration_test.dart
fvm flutter test test/features/documents/documents_screen_test.dart
fvm flutter test test/features/settings/settings_screen_test.dart
```

Expected: all pass.

- [ ] **Step 4: Full suite**

```bash
fvm flutter test
```

Expected: all pass.

---

## Execution Order

1. Endpoint constants and category lookups.
2. Auth register DTO and signup UI.
3. Business Info PATCH cleanup.
4. Documents API layer.
5. Document upload UI and Settings navigation.
6. Docs, handoff, full verification.

## Known Backend Clarification Needed

Before calling Items category work complete, verify one of these with backend:

1. Provider role can call `GET /api/v1/gift-categories?lookup=true`.
2. Backend will expose a provider-readable gift category lookup.
3. Add Item should use provider-business-categories instead of gift categories.

Current Swagger suggests option 1 may fail because gift categories are admin-protected.
