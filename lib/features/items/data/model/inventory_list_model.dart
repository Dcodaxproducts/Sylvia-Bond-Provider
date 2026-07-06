import 'package:sylvia_bond_provider/features/items/data/model/inventory_item_model.dart';

class InventoryListModel {
  final List<InventoryItemModel> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const InventoryListModel({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory InventoryListModel.fromEnvelope(Map<String, dynamic> json) {
    final dynamic data = json['data'];
    final dynamic meta = json['meta'];
    final List<dynamic> rawItems = data is List<dynamic> ? data : const <dynamic>[];
    final Map<String, dynamic> metaJson = meta is Map<String, dynamic> ? meta : const <String, dynamic>{};

    return InventoryListModel(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(InventoryItemModel.fromJson)
          .toList(growable: false),
      page: _parseInt(metaJson['page'], 1),
      limit: _parseInt(metaJson['limit'], rawItems.length),
      total: _parseInt(metaJson['total'], rawItems.length),
      totalPages: _parseInt(metaJson['totalPages'], rawItems.isEmpty ? 0 : 1),
    );
  }

  factory InventoryListModel.empty() =>
      const InventoryListModel(items: <InventoryItemModel>[], page: 1, limit: 0, total: 0, totalPages: 0);

  factory InventoryListModel.fromItems(List<InventoryItemModel> items) {
    return InventoryListModel(
      items: List<InventoryItemModel>.from(items),
      page: 1,
      limit: items.length,
      total: items.length,
      totalPages: items.isEmpty ? 0 : 1,
    );
  }

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
