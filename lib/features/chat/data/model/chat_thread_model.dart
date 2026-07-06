import 'package:flutter/widgets.dart';
import 'package:sylvia_bond_provider/features/chat/data/model/chat_message_model.dart';

const String _supportInitialMessage = 'Provider opened support chat from the app.';

class ChatThreadModel {
  final String id;
  final String threadType;
  final String sourceType;
  final String customerNameKey;
  final String orderMetaKey;
  final String customerInitials;
  final bool activeNow;
  final String lastMessagePreview;
  final String lastMessageAt;
  final List<ChatMessageModel> messages;
  final List<String> quickReplyKeys;

  const ChatThreadModel({
    required this.id,
    required this.threadType,
    required this.sourceType,
    required this.customerNameKey,
    required this.orderMetaKey,
    required this.customerInitials,
    required this.activeNow,
    required this.lastMessagePreview,
    required this.lastMessageAt,
    required this.messages,
    required this.quickReplyKeys,
  });

  bool get isSupportThread => threadType == 'SUPPORT_CHAT' || sourceType == 'SUPPORT';

  bool get hasRealSupportConversation {
    return lastMessagePreview.isNotEmpty && lastMessagePreview != _supportInitialMessage;
  }

  ChatThreadModel copyWith({
    String? id,
    String? threadType,
    String? sourceType,
    String? customerNameKey,
    String? orderMetaKey,
    String? customerInitials,
    bool? activeNow,
    String? lastMessagePreview,
    String? lastMessageAt,
    List<ChatMessageModel>? messages,
    List<String>? quickReplyKeys,
  }) {
    return ChatThreadModel(
      id: id ?? this.id,
      threadType: threadType ?? this.threadType,
      sourceType: sourceType ?? this.sourceType,
      customerNameKey: customerNameKey ?? this.customerNameKey,
      orderMetaKey: orderMetaKey ?? this.orderMetaKey,
      customerInitials: customerInitials ?? this.customerInitials,
      activeNow: activeNow ?? this.activeNow,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      messages: messages ?? this.messages,
      quickReplyKeys: quickReplyKeys ?? this.quickReplyKeys,
    );
  }

  factory ChatThreadModel.fromJson(Map<String, dynamic> json) {
    final Object? participant = json['participant'] ?? json['customer'];
    final String threadType = _string(json['threadType']).toUpperCase();
    final String sourceType = _string(json['sourceType']).toUpperCase();
    final String customerName = participant is Map<String, dynamic>
        ? _string(participant['name'] ?? participant['fullName'], fallback: 'customer')
        : _string(json['customerName'] ?? json['subject'], fallback: 'customer');
    final Object? messages = json['messages'];
    final bool isSupportThread = threadType == 'SUPPORT_CHAT';
    return ChatThreadModel(
      id: _string(json['id'] ?? json['threadId']),
      threadType: threadType,
      sourceType: sourceType,
      customerNameKey: isSupportThread ? 'support_chat' : customerName,
      orderMetaKey: isSupportThread
          ? 'support_team_active'
          : _string(json['sourceId'] ?? json['orderNumber'], fallback: 'order'),
      customerInitials: isSupportThread ? 'SC' : _initials(customerName),
      activeNow: _string(json['status']).toUpperCase() == 'ACTIVE',
      lastMessagePreview: _lastMessagePreview(json['lastMessage']),
      lastMessageAt: _string(json['lastMessageAt'] ?? json['updatedAt'] ?? json['createdAt']),
      messages: messages is List
          ? messages.whereType<Map<String, dynamic>>().map(ChatMessageModel.fromJson).toList(growable: false)
          : const <ChatMessageModel>[],
      quickReplyKeys: _stringList(json['quickReplies'] ?? json['quickReplyKeys']),
    );
  }
}

String _lastMessagePreview(dynamic value) {
  if (value is Map<String, dynamic>) {
    return _string(value['bodyPreview'] ?? value['body'] ?? value['text'] ?? value['message']);
  }
  return _string(value);
}

List<String> _stringList(dynamic value) {
  if (value is! List<dynamic>) return const <String>[];
  return value
      .map((dynamic item) => _string(item))
      .where((String item) => item.isNotEmpty)
      .toList(growable: false);
}

String _string(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String _initials(String name) {
  final List<String> parts = name.split(RegExp(r'\s+')).where((String part) => part.isNotEmpty).toList();
  if (parts.isEmpty) return 'CU';
  if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
  return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
}
