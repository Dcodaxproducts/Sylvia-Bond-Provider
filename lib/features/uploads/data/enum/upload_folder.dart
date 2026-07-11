enum UploadFolder {
  providerAvatars('provider-avatars'),
  providerLogos('provider-logos'),
  providerCovers('provider-covers'),
  providerDocuments(
    'provider-documents',
    usesDocumentPicker: true,
    addLabelKey: 'add_document',
    failureKey: 'document_upload_failed',
    limitReachedKey: 'document_limit_reached',
    allowedExtensions: <String>['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
  ),
  providerItemImages('provider-item-images'),
  chatAttachments('chat-attachments'),
  providerSupportAttachments('provider-support-attachments'),
  supportChatAttachments('support-chat-attachments');

  const UploadFolder(
    this.apiValue, {
    this.usesDocumentPicker = false,
    this.addLabelKey = 'add_media',
    this.failureKey = 'media_upload_failed',
    this.limitReachedKey = 'media_limit_reached',
    this.allowedExtensions = const <String>[],
  });

  final String apiValue;
  final bool usesDocumentPicker;
  final String addLabelKey;
  final String failureKey;
  final String limitReachedKey;
  final List<String> allowedExtensions;
}
