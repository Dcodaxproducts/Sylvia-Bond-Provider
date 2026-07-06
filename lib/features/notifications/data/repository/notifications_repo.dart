import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class NotificationsRepo {
  Future<ApiResult<Response>> getNotifications(Map<String, String> queryParams);

  Future<ApiResult<Response>> getNotificationSummary();

  Future<ApiResult<Response>> getNotificationPreferences();

  Future<ApiResult<Response>> updateNotificationPreferences(Map<String, dynamic> body);

  Future<ApiResult<Response>> markNotificationRead(String id);

  Future<ApiResult<Response>> markAllNotificationsRead();

  Future<ApiResult<Response>> processNotificationAction(String id, Map<String, dynamic> body);
}
