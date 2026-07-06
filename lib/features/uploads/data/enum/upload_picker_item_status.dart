enum UploadPickerItemStatus {
  uploading('uploading'),
  uploaded('uploaded'),
  failed('failed');

  const UploadPickerItemStatus(this.labelKey);

  final String labelKey;
}
