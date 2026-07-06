import 'refund_request_model.dart';
import 'refund_value_parser.dart';

class RefundListModel {
  final List<RefundRequestModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const RefundListModel({
    this.items = const <RefundRequestModel>[],
    this.page = 1,
    this.limit = 10,
    this.total = 0,
    this.totalPages = 1,
  });

  factory RefundListModel.fromJson(Map<String, dynamic> json) {
    final Object? data = json['data'];
    final Object? meta = json['meta'];
    final List<RefundRequestModel> items = _itemsFromData(data);
    final Map<String, dynamic> metaMap = meta is Map<String, dynamic> ? meta : const <String, dynamic>{};

    return RefundListModel(
      items: items,
      page: RefundValueParser.intValue(metaMap['page'], fallback: 1),
      limit: RefundValueParser.intValue(metaMap['limit'], fallback: items.length),
      total: RefundValueParser.intValue(metaMap['total'], fallback: items.length),
      totalPages: RefundValueParser.intValue(metaMap['totalPages'], fallback: 1),
    );
  }
}

List<RefundRequestModel> _itemsFromData(Object? data) {
  final List<dynamic>? source = data is List<dynamic>
      ? data
      : data is Map<String, dynamic> && data['items'] is List<dynamic>
      ? data['items'] as List<dynamic>
      : null;
  if (source == null) {
    return const <RefundRequestModel>[];
  }

  return source.whereType<Map<String, dynamic>>().map(RefundRequestModel.fromJson).toList(growable: false);
}
