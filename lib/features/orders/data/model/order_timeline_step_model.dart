class OrderTimelineStepModel {
  final String titleKey;
  final String subtitleKey;
  final bool completed;
  final bool active;

  const OrderTimelineStepModel({
    required this.titleKey,
    required this.subtitleKey,
    required this.completed,
    required this.active,
  });

  factory OrderTimelineStepModel.fromJson(Map<String, dynamic> json) {
    return OrderTimelineStepModel(
      titleKey: _parseString(json['title'] ?? json['status'], 'timeline_update'),
      subtitleKey: _parseString(json['description'] ?? json['note'] ?? json['createdAt'], ''),
      completed: json['completed'] is bool ? json['completed'] as bool : false,
      active: json['active'] is bool ? json['active'] as bool : false,
    );
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString().trim();
    return text.isEmpty ? fallback : text;
  }
}
