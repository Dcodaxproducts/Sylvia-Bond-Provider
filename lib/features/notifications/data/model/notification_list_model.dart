import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

import 'notification_model.dart';

class NotificationListModel {
  final List<NotificationModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const NotificationListModel({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory NotificationListModel.empty() {
    return const NotificationListModel(
      items: <NotificationModel>[],
      page: 1,
      limit: 10,
      total: 0,
      totalPages: 0,
    );
  }

  factory NotificationListModel.fromEnvelope(Map<String, dynamic> envelope) {
    final List<Map<String, dynamic>> itemMaps = parseMapList(envelope['data']);
    final Map<String, dynamic> meta = parseMap(envelope['meta']);
    return NotificationListModel(
      items: itemMaps.map(NotificationModel.fromJson).toList(growable: false),
      page: _parseInt(meta['page'], 1),
      limit: _parseInt(meta['limit'], 10),
      total: _parseInt(meta['total'], itemMaps.length),
      totalPages: _parseInt(meta['totalPages'], itemMaps.isEmpty ? 0 : 1),
    );
  }
}

int _parseInt(dynamic value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}
