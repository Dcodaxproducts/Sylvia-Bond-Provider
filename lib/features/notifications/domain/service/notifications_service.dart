import '../../data/model/models.dart';

abstract class NotificationsService {
  Future<NotificationListModel> getNotifications({required NotificationQueryModel query});

  Future<NotificationSummaryModel> getNotificationSummary();

  Future<List<NotificationSettingModel>> getNotificationPreferences();

  Future<List<NotificationSettingModel>?> updateNotificationPreferences({
    required NotificationPreferencesRequestModel request,
  });

  Future<bool> markNotificationRead(String id);

  Future<bool> markAllNotificationsRead();

  Future<bool> processNotificationAction({required String id, required String action});
}
