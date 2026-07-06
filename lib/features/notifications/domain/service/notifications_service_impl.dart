import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/value_parser.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/data/repository/notifications_repo.dart';

import 'notifications_service.dart';

class NotificationsServiceImpl implements NotificationsService {
  final NotificationsRepo notificationsRepo;

  const NotificationsServiceImpl({required this.notificationsRepo});

  @override
  Future<NotificationListModel> getNotifications({required NotificationQueryModel query}) async {
    final ApiResult<Response> result = await notificationsRepo.getNotifications(query.toQueryParams());
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      if (json != null) return NotificationListModel.fromEnvelope(json);
    }
    return NotificationListModel.empty();
  }

  @override
  Future<NotificationSummaryModel> getNotificationSummary() async {
    final Map<String, dynamic>? data = _dataFromResult(await notificationsRepo.getNotificationSummary());
    if (data == null) return NotificationSummaryModel.empty();
    return NotificationSummaryModel.fromJson(data);
  }

  @override
  Future<List<NotificationSettingModel>> getNotificationPreferences() async {
    final Map<String, dynamic>? data = _dataFromResult(await notificationsRepo.getNotificationPreferences());
    if (data == null) return NotificationPreferencesData.settings;
    return _notificationSettingsFromData(data);
  }

  @override
  Future<List<NotificationSettingModel>?> updateNotificationPreferences({
    required NotificationPreferencesRequestModel request,
  }) async {
    final ApiResult<Response> result = await notificationsRepo.updateNotificationPreferences(
      request.toJson(),
    );
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final Object? data = json?['data'];
      final Map<String, dynamic> preferenceData = data is Map
          ? Map<String, dynamic>.from(data)
          : request.toJson();
      return _notificationSettingsFromData(preferenceData);
    }
    return null;
  }

  @override
  Future<bool> markNotificationRead(String id) async {
    final ApiResult<Response> result = await notificationsRepo.markNotificationRead(id);
    return result is Success<Response>;
  }

  @override
  Future<bool> markAllNotificationsRead() async {
    final ApiResult<Response> result = await notificationsRepo.markAllNotificationsRead();
    return result is Success<Response>;
  }

  @override
  Future<bool> processNotificationAction({required String id, required String action}) async {
    final ApiResult<Response> result = await notificationsRepo.processNotificationAction(
      id,
      <String, dynamic>{'action': action},
    );
    return result is Success<Response>;
  }

  Map<String, dynamic>? _dataFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final Object? data = json?['data'];
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    if (body.isEmpty) return null;
    final Object? decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return null;
  }

  List<NotificationSettingModel> _notificationSettingsFromData(Map<String, dynamic> data) {
    return NotificationPreferencesData.settings
        .map((NotificationSettingModel setting) {
          final Map<String, dynamic> group = parseMap(data[setting.apiGroup]);
          return setting.copyWith(enabled: parseBoolValue(group[setting.apiKey], setting.enabled));
        })
        .toList(growable: false);
  }
}
