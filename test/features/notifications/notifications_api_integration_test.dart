import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_filter.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/data/repository/notifications_repo.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service_impl.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';

void main() {
  group('notifications API integration', () {
    test('repo exposes list, summary, read, read-all, and action contracts', () async {
      final _RecordingNotificationsRepo repo = _RecordingNotificationsRepo();

      await repo.getNotifications(<String, String>{'limit': '10', 'filter': 'UNREAD', 'type': 'ORDER'});
      await repo.getNotificationSummary();
      await repo.markNotificationRead('notification-1');
      await repo.markAllNotificationsRead();
      await repo.processNotificationAction('notification-1', <String, dynamic>{'action': 'VIEW_ORDER'});

      expect(repo.listQueries.single, <String, String>{'limit': '10', 'filter': 'UNREAD', 'type': 'ORDER'});
      expect(repo.summaryCalls, 1);
      expect(repo.readIds, <String>['notification-1']);
      expect(repo.readAllCalls, 1);
      expect(repo.actionRequests.single, const _NotificationActionRequest('notification-1', 'VIEW_ORDER'));
    });

    test('service parses notification list and summary envelopes', () async {
      final _RecordingNotificationsRepo repo = _RecordingNotificationsRepo(
        notificationsResult: Success<Response>(Response(_notificationsEnvelope(), 200)),
        summaryResult: Success<Response>(Response(_summaryEnvelope(), 200)),
      );
      final NotificationsService service = NotificationsServiceImpl(notificationsRepo: repo);

      final NotificationListModel list = await service.getNotifications(
        query: const NotificationQueryModel(
          filter: NotificationFilter.unread,
          type: NotificationType.order,
          limit: 5,
        ),
      );
      final NotificationSummaryModel summary = await service.getNotificationSummary();

      expect(repo.listQueries.single, <String, String>{
        'page': '1',
        'limit': '5',
        'filter': 'UNREAD',
        'type': 'ORDER',
        'groupByDate': 'true',
        'sortOrder': 'DESC',
      });
      expect(list.items.length, 2);
      expect(list.items.first.id, 'notification-1');
      expect(list.items.first.type, NotificationType.order);
      expect(list.items.first.isRead, isFalse);
      expect(list.total, 2);
      expect(summary.total, 12);
      expect(summary.unread, 3);
      expect(summary.byType[NotificationType.order], 2);
    });

    test('controller owns notification filters and read state', () async {
      final NotificationsController controller = NotificationsController(
        notificationsService: _FakeNotificationsService(),
      );

      await controller.loadNotifications(type: NotificationType.order);
      expect(controller.selectedType, NotificationType.order);
      expect(controller.notifications.length, 2);
      expect(controller.unreadCount, 1);

      final bool marked = await controller.markNotificationRead('notification-1');
      expect(marked, isTrue);
      expect(controller.notifications.first.isRead, isTrue);
      expect(controller.unreadCount, 0);

      await controller.selectFilter(NotificationFilter.unread);
      expect(controller.selectedFilter, NotificationFilter.unread);

      final bool actionProcessed = await controller.processNotificationAction(
        id: 'notification-2',
        action: 'VIEW_ORDER',
      );
      expect(actionProcessed, isTrue);

      final bool allRead = await controller.markAllNotificationsRead();
      expect(allRead, isTrue);
      expect(controller.notifications.every((NotificationModel notification) => notification.isRead), isTrue);
    });
  });
}

String _notificationsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'notification-1',
        'title': 'New order assigned',
        'message': 'Order #ORD-10293 is waiting for processing.',
        'type': 'ORDER',
        'isRead': false,
        'metadata': <String, dynamic>{'orderId': 'ORD-10293'},
        'createdAt': '2026-06-29T09:00:00.000Z',
      },
      <String, dynamic>{
        'id': 'notification-2',
        'title': 'Security update',
        'message': 'A login from a new device was detected.',
        'type': 'SECURITY',
        'isRead': true,
        'metadata': <String, dynamic>{},
        'createdAt': '2026-06-28T09:00:00.000Z',
      },
    ],
    'meta': <String, dynamic>{'page': 1, 'limit': 5, 'total': 2, 'totalPages': 1},
  });
}

String _summaryEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'total': 12,
      'unread': 3,
      'byType': <String, dynamic>{'ORDER': 2, 'SECURITY': 1},
    },
  });
}

class _RecordingNotificationsRepo implements NotificationsRepo {
  final ApiResult<Response> notificationsResult;
  final ApiResult<Response> summaryResult;
  final List<Map<String, String>> listQueries = <Map<String, String>>[];
  final List<String> readIds = <String>[];
  final List<_NotificationActionRequest> actionRequests = <_NotificationActionRequest>[];
  int summaryCalls = 0;
  int readAllCalls = 0;

  _RecordingNotificationsRepo({ApiResult<Response>? notificationsResult, ApiResult<Response>? summaryResult})
    : notificationsResult =
          notificationsResult ?? Success<Response>(Response('{"success":true,"data":[]}', 200)),
      summaryResult = summaryResult ?? Success<Response>(Response('{"success":true,"data":{}}', 200));

  @override
  Future<ApiResult<Response>> getNotifications(Map<String, String> queryParams) async {
    listQueries.add(queryParams);
    return notificationsResult;
  }

  @override
  Future<ApiResult<Response>> getNotificationSummary() async {
    summaryCalls++;
    return summaryResult;
  }

  @override
  Future<ApiResult<Response>> getNotificationPreferences() async =>
      Success<Response>(Response('{"success":true,"data":{}}', 200));

  @override
  Future<ApiResult<Response>> markAllNotificationsRead() async {
    readAllCalls++;
    return Success<Response>(Response('{"success":true}', 200));
  }

  @override
  Future<ApiResult<Response>> markNotificationRead(String id) async {
    readIds.add(id);
    return Success<Response>(Response('{"success":true}', 200));
  }

  @override
  Future<ApiResult<Response>> processNotificationAction(String id, Map<String, dynamic> body) async {
    actionRequests.add(_NotificationActionRequest(id, body['action']?.toString() ?? ''));
    return Success<Response>(Response('{"success":true}', 201));
  }

  @override
  Future<ApiResult<Response>> updateNotificationPreferences(Map<String, dynamic> body) async =>
      Success<Response>(Response('{"success":true,"data":{}}', 200));
}

class _FakeNotificationsService implements NotificationsService {
  NotificationFilter? selectedFilter;
  NotificationType? selectedType;

  @override
  Future<NotificationListModel> getNotifications({required NotificationQueryModel query}) async {
    selectedFilter = query.filter;
    selectedType = query.type;
    return NotificationListModel(
      items: <NotificationModel>[
        NotificationModel(
          id: 'notification-1',
          title: 'New order assigned',
          message: 'Order #ORD-10293 is waiting for processing.',
          type: NotificationType.order,
          isRead: false,
          metadata: const <String, dynamic>{'orderId': 'ORD-10293'},
          createdAt: DateTime.parse('2026-06-29T09:00:00.000Z'),
        ),
        NotificationModel(
          id: 'notification-2',
          title: 'Security update',
          message: 'A login from a new device was detected.',
          type: NotificationType.security,
          isRead: true,
          metadata: const <String, dynamic>{},
          createdAt: DateTime.parse('2026-06-28T09:00:00.000Z'),
        ),
      ],
      page: 1,
      limit: 10,
      total: 2,
      totalPages: 1,
    );
  }

  @override
  Future<NotificationSummaryModel> getNotificationSummary() async {
    return const NotificationSummaryModel(
      total: 2,
      unread: 1,
      byType: <NotificationType, int>{NotificationType.order: 1},
    );
  }

  @override
  Future<List<NotificationSettingModel>> getNotificationPreferences() async =>
      NotificationPreferencesData.settings;

  @override
  Future<bool> markAllNotificationsRead() async => true;

  @override
  Future<bool> markNotificationRead(String id) async => true;

  @override
  Future<bool> processNotificationAction({required String id, required String action}) async => true;

  @override
  Future<List<NotificationSettingModel>?> updateNotificationPreferences({
    required NotificationPreferencesRequestModel request,
  }) async => NotificationPreferencesData.settings;
}

class _NotificationActionRequest {
  final String id;
  final String action;

  const _NotificationActionRequest(this.id, this.action);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _NotificationActionRequest &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          action == other.action;

  @override
  int get hashCode => Object.hash(id, action);
}
