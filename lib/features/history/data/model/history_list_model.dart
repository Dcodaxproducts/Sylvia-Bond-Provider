import 'history_order_model.dart';
import 'history_value_parser.dart';

class HistoryListModel {
  final List<HistoryOrderModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const HistoryListModel({
    required this.items,
    this.page = 1,
    this.limit = 0,
    this.total = 0,
    this.totalPages = 0,
  });

  factory HistoryListModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = json['data'] is List<dynamic>
        ? json['data'] as List<dynamic>
        : <dynamic>[];
    final Map<String, dynamic> meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : <String, dynamic>{};

    return HistoryListModel(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(HistoryOrderModel.fromJson)
          .toList(growable: false),
      page: HistoryValueParser.intValue(meta['page'], fallback: 1),
      limit: HistoryValueParser.intValue(meta['limit']),
      total: HistoryValueParser.intValue(meta['total'], fallback: rawItems.length),
      totalPages: HistoryValueParser.intValue(meta['totalPages']),
    );
  }

  factory HistoryListModel.fromDataList(List<dynamic> data) {
    return HistoryListModel(
      items: data.whereType<Map<String, dynamic>>().map(HistoryOrderModel.fromJson).toList(growable: false),
      total: data.length,
    );
  }
}
