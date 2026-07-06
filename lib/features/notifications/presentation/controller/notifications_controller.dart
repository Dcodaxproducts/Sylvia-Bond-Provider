import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_filter.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationsController extends GetxController implements GetxService {
  static NotificationsController get find => Get.find<NotificationsController>();

  final NotificationsService notificationsService;

  NotificationsController({required this.notificationsService});

  NotificationListModel _notificationList = NotificationListModel.empty();
  List<NotificationModel> get notifications => _notificationList.items;

  NotificationSummaryModel _notificationSummary = NotificationSummaryModel.empty();
  NotificationSummaryModel get notificationSummary => _notificationSummary;

  NotificationQueryModel _notificationQuery = const NotificationQueryModel();
  NotificationQueryModel get notificationQuery => _notificationQuery;

  NotificationFilter get selectedFilter => _notificationQuery.filter;

  NotificationType? get selectedType => _notificationQuery.type;

  int get unreadCount => _notificationSummary.unread;

  List<NotificationSettingModel> _notificationSettings = List<NotificationSettingModel>.from(
    NotificationPreferencesData.settings,
  );
  List<NotificationSettingModel> get notificationSettings => _notificationSettings;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool _isNotificationsLoading = false;
  bool get isNotificationsLoading => _isNotificationsLoading;

  bool _hasLoadedNotifications = false;
  bool get hasLoadedNotifications => _hasLoadedNotifications;

  bool get isNotificationsInitialLoading => _isNotificationsLoading && !_hasLoadedNotifications;

  bool _isSavingNotificationPreferences = false;
  bool get isSavingNotificationPreferences => _isSavingNotificationPreferences;

  Future<void> loadNotifications({NotificationType? type}) async {
    _notificationQuery = NotificationQueryModel(filter: _notificationQuery.filter, type: type);
    _isNotificationsLoading = true;
    update();

    final List<Object> results = await Future.wait<Object>(<Future<Object>>[
      notificationsService.getNotifications(query: _notificationQuery),
      notificationsService.getNotificationSummary(),
    ]);
    _notificationList = results[0] as NotificationListModel;
    _notificationSummary = _summaryFromList(results[1] as NotificationSummaryModel);
    _hasLoadedNotifications = true;
    _isNotificationsLoading = false;
    update();
  }

  Future<void> selectFilter(NotificationFilter filter) async {
    _notificationQuery = _notificationQuery.copyWith(filter: filter);
    await loadNotifications(type: _notificationQuery.type);
  }

  Future<bool> markNotificationRead(String id) async {
    final bool marked = await notificationsService.markNotificationRead(id);
    if (!marked) return false;
    _notificationList = NotificationListModel(
      items: _notificationList.items
          .map((NotificationModel notification) {
            if (notification.id != id) return notification;
            return notification.copyWith(isRead: true);
          })
          .toList(growable: false),
      page: _notificationList.page,
      limit: _notificationList.limit,
      total: _notificationList.total,
      totalPages: _notificationList.totalPages,
    );
    _notificationSummary = _notificationSummary.copyWith(unread: _unreadFromList());
    update();
    return true;
  }

  Future<bool> markAllNotificationsRead() async {
    final bool marked = await notificationsService.markAllNotificationsRead();
    if (!marked) return false;
    _notificationList = NotificationListModel(
      items: _notificationList.items
          .map((NotificationModel notification) => notification.copyWith(isRead: true))
          .toList(growable: false),
      page: _notificationList.page,
      limit: _notificationList.limit,
      total: _notificationList.total,
      totalPages: _notificationList.totalPages,
    );
    _notificationSummary = _notificationSummary.copyWith(unread: 0);
    update();
    return true;
  }

  Future<bool> processNotificationAction({required String id, required String action}) async {
    return await notificationsService.processNotificationAction(id: id, action: action);
  }

  Future<void> loadNotificationPreferences() async {
    _isLoading = true;
    update();
    _notificationSettings = await notificationsService.getNotificationPreferences();
    _hasLoaded = true;
    _isLoading = false;
    update();
  }

  Future<bool> saveNotificationPreferences() async {
    _isSavingNotificationPreferences = true;
    update();
    final List<NotificationSettingModel>? notificationSettings = await notificationsService
        .updateNotificationPreferences(
          request: NotificationPreferencesRequestModel.fromSettings(_notificationSettings),
        );
    _isSavingNotificationPreferences = false;
    if (notificationSettings == null) {
      update();
      return false;
    }
    _notificationSettings = List<NotificationSettingModel>.from(notificationSettings);
    update();
    return true;
  }

  void toggleNotification(String id) {
    _notificationSettings = _notificationSettings
        .map((NotificationSettingModel setting) {
          if (setting.id != id) return setting;
          return setting.copyWith(enabled: !setting.enabled);
        })
        .toList(growable: false);
    update();
  }

  NotificationSummaryModel _summaryFromList(NotificationSummaryModel summary) {
    return summary.copyWith(unread: summary.unread == 0 ? _unreadFromList() : summary.unread);
  }

  int _unreadFromList() {
    return _notificationList.items.where((NotificationModel notification) => !notification.isRead).length;
  }
}
