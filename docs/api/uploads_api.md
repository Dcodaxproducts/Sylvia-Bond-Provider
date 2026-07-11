# Uploads API Contract

Updated: 2026-07-11

The Uploads feature owns shared file upload infrastructure:

`UploadsController -> UploadsService -> UploadsRepo -> ApiClient/raw HTTP PUT`

Repositories stay data-source only. Services run the upload use case:

1. `POST /api/v1/uploads/presigned-url`
2. raw `PUT` bytes to the returned presigned URL
3. `POST /api/v1/uploads/complete`

## Supported Folders

`UploadFolder` maps UI use cases to backend folder strings:

- `provider-avatars`
- `provider-logos`
- `provider-covers`
- `provider-documents`
- `provider-item-images`
- `chat-attachments`
- `provider-support-attachments`
- `support-chat-attachments`

## Reusable Picker

`UploadPicker` is a reusable presentation widget for image media and provider documents.

Responsibilities:

- Widget owns platform picker APIs: `ImagePicker` for image folders and `FilePicker` for
  `UploadFolder.providerDocuments`.
- Controller owns plain selected-item/upload state.
- Controller exposes uploaded public URLs through `uploadedUrlsFor(pickerId)`.
- Widget emits uploaded public URLs through `onChanged`.
- Feature screens serialize those URLs into their own request models.
- Provider documents accept PDF, DOC, DOCX, JPG, JPEG, and PNG.
- Non-image previews show a document icon, file name, and content type instead of trying to render bytes as
  an image.

Chat/support attachment controls remain hidden until their request flows consume emitted upload URLs.

## Failure Behavior

- Failed image items remain visible with `media_upload_failed`.
- Failed provider document items remain visible with `document_upload_failed`.
- Successful items keep their final `publicUrl`.
- Max-count rules stop extra uploads before the service call.

## Tests

- `test/features/uploads/uploads_api_integration_test.dart`
- `test/features/uploads/uploads_picker_test.dart`
