import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';

class AssignedOrderModel {
  final String id;
  final String idKey;
  final String metaKey;
  final String amount;
  final String primaryItemKey;
  final List<String> imageUrls;
  final int extraItemsCount;
  final AssignedOrderStatus status;
  final String rawStatus;

  const AssignedOrderModel({
    this.id = '',
    required this.idKey,
    required this.metaKey,
    required this.amount,
    required this.primaryItemKey,
    this.imageUrls = const <String>[],
    required this.extraItemsCount,
    required this.status,
    this.rawStatus = '',
  });

  factory AssignedOrderModel.fromJson(Map<String, dynamic> json) {
    final String rawStatus = _parseString(json['status'], AssignedOrderStatus.pending.apiValue);
    final List<Map<String, dynamic>> previews = _parseMapList(json['itemPreview']);
    final String orderNumber = _parseString(json['orderNumber'], _parseString(json['id'], 'order'));
    final int itemCount = _parseInt(json['itemCount'], previews.length);
    final String receivedAgoText = _parseString(json['receivedAgoText'], _parseString(json['createdAt'], ''));
    final String meta = receivedAgoText.isEmpty ? '$itemCount items' : '$receivedAgoText • $itemCount items';

    return AssignedOrderModel(
      id: _parseString(json['id'], orderNumber),
      idKey: orderNumber,
      metaKey: meta,
      amount: _formatMoney(amount: json['totalPayout'] ?? json['total'], currency: json['currency']),
      primaryItemKey: previews.isEmpty
          ? 'multiple_items'
          : _parseString(previews.first['name'], 'multiple_items'),
      imageUrls: previews
          .map((Map<String, dynamic> item) => _parseString(item['imageUrl'], ''))
          .where((String url) => url.isNotEmpty)
          .toList(growable: false),
      extraItemsCount: itemCount > previews.length ? itemCount - previews.length : 0,
      status: parseStatus(rawStatus),
      rawStatus: rawStatus,
    );
  }

  AssignedOrderModel copyWith({
    String? id,
    String? idKey,
    String? metaKey,
    String? amount,
    String? primaryItemKey,
    List<String>? imageUrls,
    int? extraItemsCount,
    AssignedOrderStatus? status,
    String? rawStatus,
  }) {
    return AssignedOrderModel(
      id: id ?? this.id,
      idKey: idKey ?? this.idKey,
      metaKey: metaKey ?? this.metaKey,
      amount: amount ?? this.amount,
      primaryItemKey: primaryItemKey ?? this.primaryItemKey,
      imageUrls: imageUrls ?? this.imageUrls,
      extraItemsCount: extraItemsCount ?? this.extraItemsCount,
      status: status ?? this.status,
      rawStatus: rawStatus ?? this.rawStatus,
    );
  }

  static AssignedOrderStatus parseStatus(String? value) {
    final String normalized = (value ?? '').trim().toUpperCase();
    for (final AssignedOrderStatus status in AssignedOrderStatus.values) {
      if (status.apiValue == normalized || status.actionApiValue == normalized) {
        return status == AssignedOrderStatus.all ? AssignedOrderStatus.pending : status;
      }
    }
    return AssignedOrderStatus.processing;
  }

  static List<Map<String, dynamic>> _parseMapList(dynamic value) {
    if (value is! List<dynamic>) return const <Map<String, dynamic>>[];
    return value.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String _formatMoney({required dynamic amount, required dynamic currency}) {
    final String currencyText = _parseString(currency, r'$');
    final double value = amount is num ? amount.toDouble() : double.tryParse(amount?.toString() ?? '') ?? 0;
    return '$currencyText ${value.toStringAsFixed(2)}';
  }
}
