import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'notifications_repo.dart';

class NotificationsRepoImpl implements NotificationsRepo {
  final ApiClient apiClient;

  const NotificationsRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getNotifications(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.notifications, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> getNotificationSummary() async =>
      await apiClient.get(Endpoints.notificationSummary);

  @override
  Future<ApiResult<Response>> getNotificationPreferences() async =>
      await apiClient.get(Endpoints.notificationPreferences);

  @override
  Future<ApiResult<Response>> updateNotificationPreferences(Map<String, dynamic> body) async =>
      await apiClient.patch(Endpoints.notificationPreferences, body);

  @override
  Future<ApiResult<Response>> markNotificationRead(String id) async =>
      await apiClient.patch('${Endpoints.notificationActionPrefix}$id/read', <String, dynamic>{});

  @override
  Future<ApiResult<Response>> markAllNotificationsRead() async =>
      await apiClient.patch(Endpoints.notificationReadAll, <String, dynamic>{});

  @override
  Future<ApiResult<Response>> processNotificationAction(String id, Map<String, dynamic> body) async =>
      await apiClient.post('${Endpoints.notificationActionPrefix}$id/action', body);
}
