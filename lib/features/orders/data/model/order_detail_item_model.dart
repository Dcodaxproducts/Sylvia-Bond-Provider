class OrderDetailItemModel {
  final String titleKey;
  final String subtitleKey;
  final String quantityKey;
  final String amount;
  final String? imageUrl;

  const OrderDetailItemModel({
    required this.titleKey,
    required this.subtitleKey,
    required this.quantityKey,
    required this.amount,
    this.imageUrl,
  });

  factory OrderDetailItemModel.fromJson(Map<String, dynamic> json) {
    final String currency = _parseString(json['currency'], r'$');
    final int quantity = _parseInt(json['quantity'], 1);
    final double amount = _parseDouble(json['amount'] ?? json['total'] ?? json['price']);
    return OrderDetailItemModel(
      titleKey: _parseString(json['name'] ?? json['title'], 'order_item'),
      subtitleKey: _parseString(json['description'] ?? json['variant'], ''),
      quantityKey: 'x$quantity',
      amount: '$currency ${amount.toStringAsFixed(2)}',
      imageUrl: _parseNullableString(json['imageUrl']),
    );
  }

  static int _parseInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    final String text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
