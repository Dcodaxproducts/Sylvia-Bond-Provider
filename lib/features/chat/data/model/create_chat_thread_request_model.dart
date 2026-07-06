class CreateChatThreadRequestModel {
  final String threadType;
  final String sourceType;
  final String subject;
  final String initialMessage;
  final bool createIfMissing;
  final List<String> attachmentUrls;

  const CreateChatThreadRequestModel({
    this.threadType = 'SUPPORT_CHAT',
    this.sourceType = 'SUPPORT',
    this.subject = 'Provider support',
    this.initialMessage = 'Provider opened support chat from the app.',
    this.createIfMissing = true,
    this.attachmentUrls = const <String>[],
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'threadType': threadType,
    'sourceType': sourceType,
    'subject': subject,
    'initialMessage': initialMessage,
    'createIfMissing': createIfMissing,
    if (attachmentUrls.isNotEmpty) 'attachmentUrls': attachmentUrls,
  };
}
