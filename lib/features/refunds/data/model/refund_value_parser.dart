class RefundValueParser {
  RefundValueParser._();

  static String stringValue(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }

  static int intValue(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static double doubleValue(dynamic value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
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

    final String normalizedCurrency = currency.trim();
    final String prefix = normalizedCurrency.isEmpty ? '' : '$normalizedCurrency ';
    return '$prefix$sign$grouped.${parts.last}';
  }

  static String dateText(dynamic value) {
    final String raw = stringValue(value);
    final DateTime? date = DateTime.tryParse(raw)?.toLocal();
    if (date == null) return raw;
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
