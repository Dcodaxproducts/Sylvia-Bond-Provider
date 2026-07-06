import 'notification_setting_model.dart';

class NotificationPreferencesData {
  NotificationPreferencesData._();

  static const List<NotificationSettingModel> settings = <NotificationSettingModel>[
    NotificationSettingModel(
      id: 'new_orders_toggle',
      titleKey: 'new_orders',
      subtitleKey: 'new_orders_subtitle',
      apiGroup: 'providerOrderAlerts',
      apiKey: 'newOrders',
      enabled: true,
    ),
    NotificationSettingModel(
      id: 'order_cancellations_toggle',
      titleKey: 'order_cancellations',
      subtitleKey: 'order_cancellations_subtitle',
      apiGroup: 'providerOrderAlerts',
      apiKey: 'orderCancellations',
      enabled: true,
    ),
    NotificationSettingModel(
      id: 'order_delays_toggle',
      titleKey: 'order_delays',
      subtitleKey: 'order_delays_subtitle',
      apiGroup: 'providerOrderAlerts',
      apiKey: 'orderDelays',
      enabled: false,
    ),
    NotificationSettingModel(
      id: 'security_alerts_toggle',
      titleKey: 'security_alerts',
      subtitleKey: 'security_alerts_subtitle',
      apiGroup: 'providerAccountActivity',
      apiKey: 'securityAlerts',
      enabled: true,
    ),
    NotificationSettingModel(
      id: 'login_from_new_device_toggle',
      titleKey: 'login_from_new_device',
      subtitleKey: 'login_from_new_device_subtitle',
      apiGroup: 'providerAccountActivity',
      apiKey: 'loginFromNewDevice',
      enabled: true,
    ),
    NotificationSettingModel(
      id: 'weekly_performance_summary_toggle',
      titleKey: 'weekly_performance_summary',
      subtitleKey: 'weekly_performance_summary_subtitle',
      apiGroup: 'providerMarketingUpdates',
      apiKey: 'weeklyPerformanceSummary',
      enabled: true,
    ),
    NotificationSettingModel(
      id: 'new_feature_announcements_toggle',
      titleKey: 'new_feature_announcements',
      subtitleKey: 'new_feature_announcements_subtitle',
      apiGroup: 'providerMarketingUpdates',
      apiKey: 'newFeatureAnnouncements',
      enabled: false,
    ),
    NotificationSettingModel(
      id: 'promotional_offers_toggle',
      titleKey: 'promotional_offers',
      subtitleKey: 'promotional_offers_subtitle',
      apiGroup: 'providerMarketingUpdates',
      apiKey: 'promotionalOffers',
      enabled: false,
    ),
  ];
}
