enum UploadFolder {
  providerAvatars('provider-avatars'),
  providerLogos('provider-logos'),
  providerCovers('provider-covers'),
  providerDocuments('provider-documents'),
  providerItemImages('provider-item-images'),
  chatAttachments('chat-attachments'),
  providerSupportAttachments('provider-support-attachments'),
  supportChatAttachments('support-chat-attachments');

  const UploadFolder(this.apiValue);

  final String apiValue;
}
