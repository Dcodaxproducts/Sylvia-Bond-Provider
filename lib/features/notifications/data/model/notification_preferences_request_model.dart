import 'notification_setting_model.dart';

class NotificationPreferencesRequestModel {
  final Map<String, bool> providerOrderAlerts;
  final Map<String, bool> providerAccountActivity;
  final Map<String, bool> providerMarketingUpdates;

  const NotificationPreferencesRequestModel({
    required this.providerOrderAlerts,
    required this.providerAccountActivity,
    required this.providerMarketingUpdates,
  });

  factory NotificationPreferencesRequestModel.fromSettings(List<NotificationSettingModel> settings) {
    final Map<String, bool> providerOrderAlerts = <String, bool>{};
    final Map<String, bool> providerAccountActivity = <String, bool>{};
    final Map<String, bool> providerMarketingUpdates = <String, bool>{};

    for (final NotificationSettingModel setting in settings) {
      final Map<String, bool>? group = <String, Map<String, bool>>{
        'providerOrderAlerts': providerOrderAlerts,
        'providerAccountActivity': providerAccountActivity,
        'providerMarketingUpdates': providerMarketingUpdates,
      }[setting.apiGroup];
      group?[setting.apiKey] = setting.enabled;
    }

    return NotificationPreferencesRequestModel(
      providerOrderAlerts: providerOrderAlerts,
      providerAccountActivity: providerAccountActivity,
      providerMarketingUpdates: providerMarketingUpdates,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'providerOrderAlerts': providerOrderAlerts,
      'providerAccountActivity': providerAccountActivity,
      'providerMarketingUpdates': providerMarketingUpdates,
    };
  }
}
