import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/header/home_header.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_filter.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/view/notifications_screen.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/orders_header.dart';

void main() {
  setUp(() {
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.testMode = false;
    Get.reset();
  });

  testWidgets('notifications screen loads list and supports read actions', (WidgetTester tester) async {
    final _FakeNotificationsService service = _FakeNotificationsService();
    Get.put<NotificationsController>(NotificationsController(notificationsService: service));

    await tester.pumpWidget(const _TestApp(home: NotificationsScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('notifications_screen')), findsOneWidget);
    expect(find.text('notifications'), findsWidgets);
    expect(find.text('2 unread'), findsOneWidget);
    expect(find.text('New order assigned'), findsOneWidget);
    expect(find.text('Order #ORD-10293 is waiting for processing.'), findsOneWidget);
    expect(find.text('Security update'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('notification_filter_all')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('notification_filter_unread')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('notification_filter_unread')));
    await tester.pumpAndSettle();
    expect(service.lastQuery?.filter, NotificationFilter.unread);

    await tester.tap(find.byKey(const ValueKey<String>('notification_tile_notification-1')));
    await tester.pumpAndSettle();
    expect(service.markReadIds, <String>['notification-1']);

    await tester.tap(find.byKey(const ValueKey<String>('notifications_mark_all_read_button')));
    await tester.pumpAndSettle();
    expect(service.markAllReadCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home notification button opens shared notifications screen', (WidgetTester tester) async {
    Get.put<HomeController>(HomeController(homeService: const _FakeHomeService()));
    Get.put<NotificationsController>(
      NotificationsController(notificationsService: _FakeNotificationsService()),
    );

    await tester.pumpWidget(
      const _TestApp(
        home: Scaffold(body: Center(child: HomeHeader())),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('home_notification_button')));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('notifications_screen')), findsOneWidget);
  });

  testWidgets('orders notification button opens shared notifications route', (WidgetTester tester) async {
    final _FakeNotificationsService service = _FakeNotificationsService();
    Get.put<NotificationsController>(NotificationsController(notificationsService: service));

    await tester.pumpWidget(
      const _TestApp(
        home: Scaffold(body: SafeArea(child: OrdersHeader())),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('orders_notification_button')));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('notifications_screen')), findsOneWidget);
    expect(service.lastQuery?.type, isNull);
  });
}

class _TestApp extends StatelessWidget {
  final Widget home;

  const _TestApp({required this.home});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (BuildContext context, Widget? child) => GetMaterialApp(home: home),
    );
  }
}

class _FakeHomeService implements HomeService {
  const _FakeHomeService();

  @override
  Future<HomeDashboardModel> getDashboard() async => HomeDashboardModel.empty();
}

class _FakeNotificationsService implements NotificationsService {
  NotificationQueryModel? lastQuery;
  final List<String> markReadIds = <String>[];
  int markAllReadCount = 0;

  @override
  Future<NotificationListModel> getNotifications({required NotificationQueryModel query}) async {
    lastQuery = query;
    final List<NotificationModel> items = <NotificationModel>[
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
        isRead: false,
        metadata: const <String, dynamic>{},
        createdAt: DateTime.parse('2026-06-28T09:00:00.000Z'),
      ),
    ];
    return NotificationListModel(
      items: query.filter == NotificationFilter.unread
          ? items.where((NotificationModel notification) => !notification.isRead).toList(growable: false)
          : items,
      page: 1,
      limit: 10,
      total: items.length,
      totalPages: 1,
    );
  }

  @override
  Future<NotificationSummaryModel> getNotificationSummary() async {
    return const NotificationSummaryModel(
      total: 2,
      unread: 2,
      byType: <NotificationType, int>{NotificationType.order: 1, NotificationType.security: 1},
    );
  }

  @override
  Future<List<NotificationSettingModel>> getNotificationPreferences() async =>
      NotificationPreferencesData.settings;

  @override
  Future<bool> markAllNotificationsRead() async {
    markAllReadCount++;
    return true;
  }

  @override
  Future<bool> markNotificationRead(String id) async {
    markReadIds.add(id);
    return true;
  }

  @override
  Future<bool> processNotificationAction({required String id, required String action}) async => true;

  @override
  Future<List<NotificationSettingModel>?> updateNotificationPreferences({
    required NotificationPreferencesRequestModel request,
  }) async => NotificationPreferencesData.settings;
}
