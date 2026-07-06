class HistoryValueParser {
  HistoryValueParser._();

  static String stringValue(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static double doubleValue(dynamic value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static int intValue(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static String money(dynamic amount, {String currency = 'PKR'}) {
    final double value = doubleValue(amount);
    final String sign = value < 0 ? '-' : '';
    final String fixed = value.abs().toStringAsFixed(2);
    final List<String> parts = fixed.split('.');
    final String whole = parts.first;
    final StringBuffer grouped = StringBuffer();

    for (int index = 0; index < whole.length; index += 1) {
      final int reverseIndex = whole.length - index;
      grouped.write(whole[index]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        grouped.write(',');
      }
    }

    final String prefix = currency.trim().isEmpty ? '' : '${currency.trim()} ';
    return '$prefix$sign$grouped.${parts.last}';
  }

  static String percent(dynamic value, {bool signed = false}) {
    final double number = doubleValue(value);
    final String prefix = signed && number > 0 ? '+' : '';
    return '$prefix${number.toStringAsFixed(1)}%';
  }

  static double normalized(double value, double max) {
    if (max <= 0) return 0;
    return (value / max).clamp(0, 1).toDouble();
  }
}
