class NotificationSettingModel {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final String apiGroup;
  final String apiKey;
  final bool enabled;

  const NotificationSettingModel({
    required this.id,
    required this.titleKey,
    required this.subtitleKey,
    required this.apiGroup,
    required this.apiKey,
    required this.enabled,
  });

  NotificationSettingModel copyWith({bool? enabled}) {
    return NotificationSettingModel(
      id: id,
      titleKey: titleKey,
      subtitleKey: subtitleKey,
      apiGroup: apiGroup,
      apiKey: apiKey,
      enabled: enabled ?? this.enabled,
    );
  }
}
