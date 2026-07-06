import 'package:sylvia_bond_provider/features/chat/data/enum/chat_message_type.dart';

class SendChatMessageRequestModel {
  final String body;
  final ChatMessageType messageType;
  final List<String> attachmentUrls;

  const SendChatMessageRequestModel({
    required this.body,
    this.messageType = ChatMessageType.text,
    this.attachmentUrls = const <String>[],
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'messageType': messageType.apiValue,
    'body': body,
    if (attachmentUrls.isNotEmpty) 'attachmentUrls': attachmentUrls,
  };
}
