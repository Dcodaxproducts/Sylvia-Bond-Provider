import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/data/repository/notifications_repo.dart';
import 'package:sylvia_bond_provider/features/notifications/data/repository/notifications_repo_impl.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service_impl.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';

void main() {
  group('notification preferences API integration', () {
    test('repo calls notification preferences endpoint with maps only', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final NotificationsRepo repo = NotificationsRepoImpl(apiClient: apiClient);

      await repo.getNotificationPreferences();
      await repo.updateNotificationPreferences(<String, dynamic>{
        'providerOrderAlerts': <String, bool>{'newOrders': false},
      });

      expect(apiClient.getRequests, <String>[Endpoints.notificationPreferences]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.notificationPreferences, <String, dynamic>{
          'providerOrderAlerts': <String, bool>{'newOrders': false},
        }),
      ]);
    });

    test('service parses preference envelope and serializes grouped settings', () async {
      final _StubNotificationsRepo repo = _StubNotificationsRepo(
        notificationPreferencesResult: Success<Response>(Response(_notificationPreferencesEnvelope(), 200)),
        updateNotificationPreferencesResult: Success<Response>(
          Response(_updatedNotificationPreferencesEnvelope(), 200),
        ),
      );
      final NotificationsService service = NotificationsServiceImpl(notificationsRepo: repo);

      final List<NotificationSettingModel> notificationPreferences = await service
          .getNotificationPreferences();
      final List<NotificationSettingModel>? updatedNotificationPreferences = await service
          .updateNotificationPreferences(
            request: NotificationPreferencesRequestModel.fromSettings(
              notificationPreferences
                  .map((NotificationSettingModel setting) {
                    if (setting.id == 'new_orders_toggle') return setting.copyWith(enabled: true);
                    return setting;
                  })
                  .toList(growable: false),
            ),
          );

      expect(
        notificationPreferences
            .firstWhere((NotificationSettingModel setting) => setting.id == 'new_orders_toggle')
            .enabled,
        isFalse,
      );
      expect(
        notificationPreferences
            .firstWhere((NotificationSettingModel setting) => setting.id == 'order_delays_toggle')
            .enabled,
        isTrue,
      );
      expect(repo.notificationPreferenceBodies.single, <String, dynamic>{
        'providerOrderAlerts': <String, bool>{
          'newOrders': true,
          'orderCancellations': true,
          'orderDelays': true,
        },
        'providerAccountActivity': <String, bool>{'securityAlerts': false, 'loginFromNewDevice': true},
        'providerMarketingUpdates': <String, bool>{
          'weeklyPerformanceSummary': true,
          'newFeatureAnnouncements': true,
          'promotionalOffers': false,
        },
      });
      expect(
        updatedNotificationPreferences
            ?.firstWhere((NotificationSettingModel setting) => setting.id == 'new_orders_toggle')
            .enabled,
        isTrue,
      );
    });

    test('controller owns preference toggle and saving state', () async {
      final NotificationsController controller = NotificationsController(
        notificationsService: _FakeNotificationsService(),
      );

      await controller.loadNotificationPreferences();
      expect(controller.hasLoaded, isTrue);
      expect(
        controller.notificationSettings
            .firstWhere((NotificationSettingModel setting) => setting.id == 'new_orders_toggle')
            .enabled,
        isFalse,
      );

      controller.toggleNotification('new_orders_toggle');
      final bool saved = await controller.saveNotificationPreferences();

      expect(saved, isTrue);
      expect(controller.isSavingNotificationPreferences, isFalse);
    });
  });
}

String _notificationPreferencesEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'providerOrderAlerts': <String, bool>{
        'newOrders': false,
        'orderCancellations': true,
        'orderDelays': true,
      },
      'providerAccountActivity': <String, bool>{'securityAlerts': false, 'loginFromNewDevice': true},
      'providerMarketingUpdates': <String, bool>{
        'weeklyPerformanceSummary': true,
        'newFeatureAnnouncements': true,
        'promotionalOffers': false,
      },
    },
  });
}

String _updatedNotificationPreferencesEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'providerOrderAlerts': <String, bool>{
        'newOrders': true,
        'orderCancellations': true,
        'orderDelays': true,
      },
      'providerAccountActivity': <String, bool>{'securityAlerts': false, 'loginFromNewDevice': true},
      'providerMarketingUpdates': <String, bool>{
        'weeklyPerformanceSummary': true,
        'newFeatureAnnouncements': true,
        'promotionalOffers': false,
      },
    },
  });
}

class _StubNotificationsRepo implements NotificationsRepo {
  final ApiResult<Response> notificationPreferencesResult;
  final ApiResult<Response> updateNotificationPreferencesResult;
  final List<Map<String, dynamic>> notificationPreferenceBodies = <Map<String, dynamic>>[];

  _StubNotificationsRepo({
    required this.notificationPreferencesResult,
    required this.updateNotificationPreferencesResult,
  });

  @override
  Future<ApiResult<Response>> getNotificationPreferences() async => notificationPreferencesResult;

  @override
  Future<ApiResult<Response>> getNotifications(Map<String, String> queryParams) async =>
      Success<Response>(Response('{"success":true,"data":[]}', 200));

  @override
  Future<ApiResult<Response>> getNotificationSummary() async =>
      Success<Response>(Response('{"success":true,"data":{}}', 200));

  @override
  Future<ApiResult<Response>> markAllNotificationsRead() async =>
      Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> markNotificationRead(String id) async =>
      Success<Response>(Response('{"success":true}', 200));

  @override
  Future<ApiResult<Response>> processNotificationAction(String id, Map<String, dynamic> body) async =>
      Success<Response>(Response('{"success":true}', 201));

  @override
  Future<ApiResult<Response>> updateNotificationPreferences(Map<String, dynamic> body) async {
    notificationPreferenceBodies.add(body);
    return updateNotificationPreferencesResult;
  }
}

class _FakeNotificationsService implements NotificationsService {
  @override
  Future<NotificationListModel> getNotifications({required NotificationQueryModel query}) async =>
      NotificationListModel.empty();

  @override
  Future<NotificationSummaryModel> getNotificationSummary() async => NotificationSummaryModel.empty();

  @override
  Future<List<NotificationSettingModel>> getNotificationPreferences() async {
    await Future<void>.delayed(Duration.zero);
    return NotificationPreferencesData.settings
        .map((NotificationSettingModel setting) {
          if (setting.id == 'new_orders_toggle') return setting.copyWith(enabled: false);
          return setting;
        })
        .toList(growable: false);
  }

  @override
  Future<List<NotificationSettingModel>?> updateNotificationPreferences({
    required NotificationPreferencesRequestModel request,
  }) async => NotificationPreferencesData.settings;

  @override
  Future<bool> markAllNotificationsRead() async => true;

  @override
  Future<bool> markNotificationRead(String id) async => true;

  @override
  Future<bool> processNotificationAction({required String id, required String action}) async => true;
}

class _RecordingApiClient implements ApiClient {
  final List<String> getRequests = <String>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(uri);
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{"success":true,"data":{}}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BodyRequest &&
          runtimeType == other.runtimeType &&
          uri == other.uri &&
          _mapEquals(body, other.body);

  @override
  int get hashCode => Object.hash(uri, Object.hashAll(body.entries));
}

bool _mapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    final Object? rightValue = right[entry.key];
    final Object? leftValue = entry.value;
    if (leftValue is Map && rightValue is Map) {
      if (!_mapEquals(Map<String, dynamic>.from(leftValue), Map<String, dynamic>.from(rightValue))) {
        return false;
      }
      continue;
    }
    if (rightValue != leftValue) return false;
  }
  return true;
}
