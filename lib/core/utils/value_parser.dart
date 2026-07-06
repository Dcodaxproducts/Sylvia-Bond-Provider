String parseStringValue(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

bool parseBoolValue(dynamic value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final String normalized = value.toLowerCase().trim();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return fallback;
}

double? parseNullableDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

Map<String, dynamic> parseMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> parseMapList(dynamic value) {
  if (value is! List) return const <Map<String, dynamic>>[];
  return value.map(parseMap).where((Map<String, dynamic> item) => item.isNotEmpty).toList(growable: false);
}

List<String> parseStringList(dynamic value) {
  if (value is! List) return const <String>[];
  return value.map((dynamic item) => item?.toString() ?? '').where((String item) => item.isNotEmpty).toList();
}

String formatMemberSince(dynamic value, {String fallback = ''}) {
  final String raw = parseStringValue(value);
  if (raw.isEmpty) return fallback;
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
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
  return 'Member since ${months[parsed.month - 1]} ${parsed.year}';
}
