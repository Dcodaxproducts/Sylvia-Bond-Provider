# Uploads API Contract

Updated: 2026-06-30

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

`UploadPicker` is a reusable presentation widget for item/chat/support media.

Responsibilities:

- Widget owns `ImagePicker` and platform UI picking.
- Controller owns plain selected-item/upload state.
- Controller exposes uploaded public URLs through `uploadedUrlsFor(pickerId)`.
- Widget emits uploaded public URLs through `onChanged`.
- Feature screens serialize those URLs into their own request models.

Current picker supports image media through `image_picker`. Document/file attachments need a follow-up package/UX decision before support documents are exposed.

## Failure Behavior

- Failed upload items remain visible with `media_upload_failed`.
- Successful items keep their final `publicUrl`.
- Max-count rules stop extra uploads before the service call.

## Tests

- `test/features/uploads/uploads_api_integration_test.dart`
- `test/features/uploads/uploads_picker_test.dart`
