import 'package:sylvia_bond_provider/core/utils/value_parser.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';

class NotificationSummaryModel {
  final int total;
  final int unread;
  final Map<NotificationType, int> byType;

  const NotificationSummaryModel({required this.total, required this.unread, required this.byType});

  factory NotificationSummaryModel.empty() {
    return const NotificationSummaryModel(total: 0, unread: 0, byType: <NotificationType, int>{});
  }

  factory NotificationSummaryModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> byTypeMap = parseMap(json['byType']);
    return NotificationSummaryModel(
      total: _parseInt(json['total'], 0),
      unread: _parseInt(json['unread'], 0),
      byType: <NotificationType, int>{
        for (final NotificationType type in NotificationType.values)
          if (byTypeMap.containsKey(type.apiValue)) type: _parseInt(byTypeMap[type.apiValue], 0),
      },
    );
  }

  NotificationSummaryModel copyWith({int? total, int? unread, Map<NotificationType, int>? byType}) {
    return NotificationSummaryModel(
      total: total ?? this.total,
      unread: unread ?? this.unread,
      byType: byType ?? this.byType,
    );
  }
}

int _parseInt(dynamic value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
