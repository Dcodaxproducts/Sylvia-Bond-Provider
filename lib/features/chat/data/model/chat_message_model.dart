import 'package:sylvia_bond_provider/features/chat/data/enum/chat_message_type.dart';

class ChatMessageModel {
  final String id;
  final String bodyKey;
  final String timeKey;
  final ChatMessageType type;
  final bool fromProvider;
  final String? asset;

  const ChatMessageModel({
    required this.id,
    required this.bodyKey,
    required this.timeKey,
    required this.type,
    required this.fromProvider,
    this.asset,
  });

  ChatMessageModel copyWith({
    String? id,
    String? bodyKey,
    String? timeKey,
    ChatMessageType? type,
    bool? fromProvider,
    String? asset,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      bodyKey: bodyKey ?? this.bodyKey,
      timeKey: timeKey ?? this.timeKey,
      type: type ?? this.type,
      fromProvider: fromProvider ?? this.fromProvider,
      asset: asset ?? this.asset,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: _string(json['id'] ?? json['messageId']),
      bodyKey: _string(json['body'] ?? json['text'], fallback: 'chat_message'),
      timeKey: _dateLabel(json['createdAt']),
      type: _messageType(json['messageType'] ?? json['type']),
      fromProvider: _isProviderSender(json),
    );
  }
}

ChatMessageType _messageType(dynamic value) {
  final String text = _string(value).toUpperCase();
  for (final ChatMessageType type in ChatMessageType.values) {
    if (type.apiValue == text) {
      return type;
    }
  }
  return ChatMessageType.text;
}

bool _isProviderSender(Map<String, dynamic> json) {
  final String senderRole = _string(json['senderRole'] ?? json['senderType'] ?? json['role']).toUpperCase();
  if (senderRole == 'PROVIDER' || senderRole == 'PARTICIPANT') {
    return true;
  }
  final Object? sender = json['sender'];
  if (sender is Map<String, dynamic>) {
    final String nestedRole = _string(sender['role']).toUpperCase();
    return nestedRole == 'PROVIDER' || nestedRole == 'PARTICIPANT';
  }
  return false;
}

String _string(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String _dateLabel(dynamic value) {
  final DateTime? parsed = DateTime.tryParse(_string(value));
  if (parsed == null) return 'just_now';
  return '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
}
