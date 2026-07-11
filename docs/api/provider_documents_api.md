# Provider Documents API

Updated: 2026-07-11

## Ownership

Provider documents own a complete feature slice:

`DocumentsController -> DocumentsService -> DocumentsRepo -> ApiClient`

Settings is a navigation hub only. Opening Settings does not load document APIs. `DocumentsScreen` starts
the definition and provider-submission reads together when the route opens.

## Endpoints

| Method | Route | Purpose |
| --- | --- | --- |
| `GET` | `/api/v1/provider/documents` | Fetch active document definitions. |
| `GET` | `/api/v1/provider/documents/my` | Fetch definitions with this provider's submission status. |
| `POST` | `/api/v1/provider/documents` | Submit an uploaded document URL. |
| `PATCH` | `/api/v1/provider/documents/{id}` | Replace an existing submission file and reset status to `PENDING`. |

All four routes require an authenticated `PROVIDER` session.

## Submit Body

```json
{
  "documentId": "document_definition_id",
  "fileUrl": "provider-documents/business-license.pdf"
}
```

`SubmitDocumentRequestModel` owns this two-field request. The service serializes it before passing a map to
the repository.

## Re-upload Body

```json
{
  "fileUrl": "provider-documents/business-license-updated.pdf"
}
```

The update request has one field, so no wrapper model is used. `DocumentsServiceImpl` creates the primitive
map before calling the repository.

## Upload Flow

1. `UploadPicker` uses `FilePicker` for `UploadFolder.providerDocuments`.
2. The shared Uploads feature requests a presigned URL.
3. Raw bytes are uploaded to the presigned URL.
4. The upload is completed and emits its public URL.
5. `DocumentUploadSheet` passes that URL to submit or re-upload.

Accepted picker extensions: PDF, DOC, DOCX, JPG, JPEG, and PNG.

## UI States

- Initial route load uses a shimmer.
- Empty definitions use a retryable empty state.
- Cards identify required and optional documents.
- Submitted cards render `PENDING`, `APPROVED`, `REJECTED`, or unknown status.
- Missing submissions expose Upload; existing submissions expose Re-upload.
- Definitions and submissions are merged so remaining requirements stay visible after the first upload.

## Verification

- Live `GET /api/v1/provider/documents` returned HTTP 200 with two definitions on 2026-07-10.
- Live `GET /api/v1/provider/documents/my` returned HTTP 200 with two records on 2026-07-10.
- Live POST/PATCH were not performed because they mutate the approved QA provider account.
- Widget tests verify picker URL -> submit and picker URL -> re-upload paths with recording services.

Relevant tests:

- `test/features/documents/documents_api_integration_test.dart`
- `test/features/documents/documents_screen_test.dart`
- `test/features/uploads/uploads_picker_test.dart`
- `test/features/settings/settings_screen_test.dart`
