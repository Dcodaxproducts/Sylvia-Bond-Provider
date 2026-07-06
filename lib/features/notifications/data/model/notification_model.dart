import 'package:sylvia_bond_provider/core/utils/value_parser.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final Map<String, dynamic> metadata;
  final DateTime? createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.metadata,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: parseStringValue(json['id']),
      title: parseStringValue(json['title']),
      message: parseStringValue(json['message']),
      type: _parseNotificationType(json['type']),
      isRead: parseBoolValue(json['isRead']),
      metadata: parseMap(json['metadata']),
      createdAt: DateTime.tryParse(parseStringValue(json['createdAt'])),
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      metadata: metadata,
      createdAt: createdAt,
    );
  }
}

NotificationType _parseNotificationType(dynamic value) {
  final String apiValue = parseStringValue(value).toUpperCase();
  for (final NotificationType type in NotificationType.values) {
    if (type.apiValue == apiValue) return type;
  }
  return NotificationType.system;
}
