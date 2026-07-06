double payoutDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value.replaceAll(RegExp(r'[^0-9.-]'), '')) ?? 0;
  }
  return 0;
}

String payoutString(dynamic value, {String fallback = ''}) {
  if (value == null) {
    return fallback;
  }
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

bool payoutBool(dynamic value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    final String normalized = value.toLowerCase().trim();
    return normalized == 'true' || normalized == '1' || normalized == 'yes';
  }
  return false;
}

String payoutMoney(dynamic value, {String currency = 'USD'}) {
  final double amount = payoutDouble(value);
  final String formatted = _withThousands(amount.toStringAsFixed(2));
  final String normalizedCurrency = currency.toUpperCase().trim();
  if (normalizedCurrency == 'USD' || normalizedCurrency.isEmpty) {
    return '\$$formatted';
  }
  return '$normalizedCurrency $formatted';
}

String payoutLastFour(String value) {
  final RegExpMatch? maskedMatch = RegExp(r'(\d{4})\s*$').firstMatch(value);
  if (maskedMatch != null) {
    return maskedMatch.group(1)!;
  }
  final String digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length <= 4) {
    return digits;
  }
  return digits.substring(digits.length - 4);
}

String payoutDateLabel(dynamic value) {
  final String raw = payoutString(value, fallback: 'today');
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }

  const List<String> months = <String>[
    'jan',
    'feb',
    'mar',
    'apr',
    'may',
    'jun',
    'jul',
    'aug',
    'sep',
    'oct',
    'nov',
    'dec',
  ];
  final String month = months[parsed.month - 1];
  return '${month}_${parsed.day}_${parsed.year}';
}

String _withThousands(String value) {
  final List<String> parts = value.split('.');
  final String whole = parts.first;
  final String decimals = parts.length > 1 ? parts.last : '00';
  final StringBuffer buffer = StringBuffer();

  for (int index = 0; index < whole.length; index++) {
    final int reverseIndex = whole.length - index;
    buffer.write(whole[index]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write(',');
    }
  }

  return '${buffer.toString()}.$decimals';
}
