class OrderRejectReasonModel {
  final String key;
  final String label;

  const OrderRejectReasonModel({required this.key, required this.label});

  factory OrderRejectReasonModel.fromJson(Map<String, dynamic> json) {
    return OrderRejectReasonModel(key: _parseString(json['key'], ''), label: _parseString(json['label'], ''));
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
