class AssignedOrderSummaryModel {
  final String titleKey;
  final String valueKey;

  const AssignedOrderSummaryModel({required this.titleKey, required this.valueKey});

  static List<AssignedOrderSummaryModel> fromSummaryJson(Map<String, dynamic> json) {
    final String currency = _parseString(json['currency'], r'$');
    return <AssignedOrderSummaryModel>[
      AssignedOrderSummaryModel(
        titleKey: 'todays_volume',
        valueKey: '${_parseInt(json['todayOrderCount'])} Orders',
      ),
      AssignedOrderSummaryModel(
        titleKey: 'revenue',
        valueKey: '$currency ${_formatDecimal(_parseDouble(json['todayRevenue']))}',
      ),
    ];
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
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

  static String _formatDecimal(double value) {
    final String fixed = value.toStringAsFixed(2);
    final List<String> parts = fixed.split('.');
    final String whole = parts.first;
    final StringBuffer buffer = StringBuffer();
    for (int index = 0; index < whole.length; index++) {
      final int reverseIndex = whole.length - index;
      buffer.write(whole[index]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) buffer.write(',');
    }
    return '${buffer.toString()}.${parts.last}';
  }
}
