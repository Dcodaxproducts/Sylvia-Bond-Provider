class OrderCustomerModel {
  final String nameKey;
  final String metaKey;

  const OrderCustomerModel({required this.nameKey, required this.metaKey});

  factory OrderCustomerModel.fromJson(Map<String, dynamic> json) {
    final String name = _parseString(json['name'], 'customer');
    final String phone = _parseString(json['phone'], '');
    return OrderCustomerModel(nameKey: name, metaKey: phone);
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
