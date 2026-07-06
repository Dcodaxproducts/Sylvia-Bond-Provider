import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/dashboard/domain/binding/dashboard_binding.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/view/dashboard_screen.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';
import 'package:sylvia_bond_provider/features/history/domain/binding/history_binding.dart';
import 'package:sylvia_bond_provider/features/history/presentation/controller/history_controller.dart';
import 'package:sylvia_bond_provider/features/history/presentation/view/order_history_performance_screen.dart';
import 'package:sylvia_bond_provider/features/history/presentation/view/performance_analytics_screen.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    _registerFailingApiClient();
    HistoryBinding().dependencies();
  });

  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('history feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/history/data/enum/history_order_status.dart',
      'lib/features/history/data/model/models.dart',
      'lib/features/history/data/model/history_data_model.dart',
      'lib/features/history/data/model/history_order_model.dart',
      'lib/features/history/data/model/history_query_model.dart',
      'lib/features/history/data/model/history_analytics_query_model.dart',
      'lib/features/history/data/model/history_export_query_model.dart',
      'lib/features/history/data/model/history_performance_model.dart',
      'lib/features/history/data/model/history_revenue_model.dart',
      'lib/features/history/data/model/history_ratings_model.dart',
      'lib/features/history/data/repository/history_repo.dart',
      'lib/features/history/data/repository/history_repo_impl.dart',
      'lib/features/history/domain/service/history_service.dart',
      'lib/features/history/domain/service/history_service_impl.dart',
      'lib/features/history/domain/binding/history_binding.dart',
      'lib/features/history/presentation/controller/history_controller.dart',
      'lib/features/history/presentation/view/order_history_performance_screen.dart',
      'lib/features/history/presentation/view/performance_analytics_screen.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    expect(File('lib/features/history/data/model/history_models.dart').existsSync(), isFalse);
    expect(Directory('lib/features/history/data/model/dummy').existsSync(), isFalse);

    final String bindingSource = File(
      'lib/features/history/domain/binding/history_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/history/presentation/controller/history_controller.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<HistoryRepo>'));
    expect(bindingSource, contains('Get.lazyPut<HistoryService>'));
    expect(bindingSource, contains('HistoryController(historyService: Get.find())'));
    expect(controllerSource, contains('final HistoryService historyService'));
    expect(controllerSource, isNot(contains('TextEditingController')));
    expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
  });

  test('history controller stores selected order status without local filtering', () async {
    final HistoryController controller = HistoryController.find;
    await controller.loadHistory();

    expect(controller.data.completionRate, '98.2%');
    expect(controller.data.orders.length, 5);
    expect(controller.selectedStatus, HistoryOrderStatus.all);
    expect(controller.visibleOrders.length, controller.data.orders.length);

    await controller.selectStatus(HistoryOrderStatus.pending);
    expect(controller.selectedStatus, HistoryOrderStatus.pending);
    expect(controller.visibleOrders.length, controller.data.orders.length);

    await controller.selectStatus(HistoryOrderStatus.completed);
    expect(controller.selectedStatus, HistoryOrderStatus.completed);
    expect(controller.visibleOrders.length, controller.data.orders.length);
  });

  testWidgets('order history performance screen matches P-08 entry structure', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              HistoryBinding().dependencies();
            }),
            home: const OrderHistoryPerformanceScreen(),
          );
        },
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('order_history_performance_screen')), findsOneWidget);
    expect(find.text('order_history_performance'), findsOneWidget);
    expect(find.text('completion_rate'), findsOneWidget);
    expect(find.text('98.2%'), findsOneWidget);
    expect(find.text('Target: 95.0%'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_order_filters')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_search_field')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_status_all')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_date_range_button')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_sort_dropdown')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('history_order_filters'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey<String>('history_completion_summary_card'))).dy),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('history_date_range_button'))).height,
      lessThan(44),
    );
    expect(tester.getSize(find.byKey(const ValueKey<String>('history_sort_dropdown'))).height, lessThan(44));
    expect(find.text('weekly_revenue'), findsOneWidget);
    expect(find.text('PKR 12,450.00'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_revenue_chart')), findsOneWidget);
    final Container completionCard = tester.widget<Container>(
      find.byKey(const ValueKey<String>('history_completion_summary_card')),
    );
    final BoxDecoration completionDecoration = completionCard.decoration! as BoxDecoration;
    expect(completionDecoration.borderRadius, AppRadius.r12);

    final Finder historyScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_history'), 220, scrollable: historyScroll);
    expect(find.text('order_history'), findsOneWidget);
    expect(find.text('view_all'), findsNothing);
    expect(find.text('history_order_1204'), findsWidgets);

    await tester.drag(historyScroll, const Offset(0, 700));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('history_completion_summary_card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('performance_analytics_screen')), findsOneWidget);
  });

  testWidgets('performance analytics screen shows only analytics metrics and revenue chart', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              HistoryBinding().dependencies();
            }),
            home: const PerformanceAnalyticsScreen(),
          );
        },
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('performance_analytics_screen')), findsOneWidget);
    expect(find.text('performance_analytics'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_analytics_range_tabs')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_analytics_range_today')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_analytics_range_thisWeek')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_analytics_range_thisMonth')), findsOneWidget);
    expect(find.text('total_revenue'), findsOneWidget);
    expect(find.text('PKR 1,240.00'), findsWidgets);
    expect(find.text('completion'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('history_weekly_bar_chart')), findsOneWidget);
    final Finder scroll = find.byType(Scrollable).first;
    await tester.drag(scroll, const Offset(0, -520));
    await tester.pumpAndSettle();

    expect(find.text('ratings_summary'), findsNothing);
    expect(find.text('save_changes'), findsNothing);
    expect(find.text('recent_orders'), findsNothing);
    expect(find.text('filter'), findsNothing);
    expect(find.byKey(const ValueKey<String>('history_status_all')), findsNothing);
    expect(find.byKey(const ValueKey<String>('history_status_completed')), findsNothing);
    expect(find.byKey(const ValueKey<String>('history_status_pending')), findsNothing);
    expect(find.byKey(const ValueKey<String>('history_status_cancelled')), findsNothing);
    expect(find.byKey(const ValueKey<String>('history_status_draft')), findsNothing);
    expect(find.text('history_order_1206'), findsNothing);
  });

  testWidgets('home see all opens order history performance route', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              HistoryBinding().dependencies();
              DashboardBinding().dependencies();
              _registerFakeHome();
            }),
            home: const DashboardScreen(),
          );
        },
      ),
    );
    await tester.pump();

    final Finder scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('see_all'), 320, scrollable: scroll);
    final Finder seeAllButton = find.ancestor(of: find.text('see_all'), matching: find.byType(TextButton));
    await tester.tap(seeAllButton);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('order_history_performance_screen')), findsOneWidget);
    expect(find.text('order_history_performance'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _registerFailingApiClient() {
  if (Get.isRegistered<ApiClient>()) return;
  Get.lazyPut<ApiClient>(() => _FailingApiClient());
}

void _registerFakeHome() {
  Get.lazyPut<HomeController>(() => HomeController(homeService: const _FakeHomeService()));
}

class _FakeHomeService implements HomeService {
  const _FakeHomeService();

  @override
  Future<HomeDashboardModel> getDashboard() async => HomeDashboardModel.empty();
}

class _FailingApiClient implements ApiClient {
  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<http.Response>> delete(String url, {Map<String, String>? headers}) async {
    return const Failure<http.Response>('test fallback');
  }

  @override
  Future<ApiResult<http.Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    if (uri == Endpoints.providerOrdersHistory || uri == Endpoints.providerOrdersRecent) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":[{"id":"history_order_1204","orderNumber":"history_order_1204","amount":124.5,"currency":"PKR","status":"COMPLETED","createdAt":"2026-06-01T00:00:00.000Z"},{"id":"history_order_1205","orderNumber":"history_order_1205","amount":156,"currency":"PKR","status":"COMPLETED","createdAt":"2026-06-02T00:00:00.000Z"},{"id":"history_order_1206","orderNumber":"history_order_1206","amount":89.5,"currency":"PKR","status":"PENDING","createdAt":"2026-06-03T00:00:00.000Z"},{"id":"history_order_1207","orderNumber":"history_order_1207","amount":204,"currency":"PKR","status":"CANCELLED","createdAt":"2026-06-04T00:00:00.000Z"},{"id":"history_order_1208","orderNumber":"history_order_1208","amount":132.25,"currency":"PKR","status":"PENDING","createdAt":"2026-06-05T00:00:00.000Z"}],"meta":{"page":1,"limit":10,"total":5,"totalPages":1}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerOrdersPerformance) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"completionRate":98.2,"completionRateTarget":95,"completionDelta":0.5,"weeklyRevenue":12450,"weeklyRevenueDelta":12.5,"totalOrders":5,"completedOrders":2,"pendingOrders":2,"cancelledOrders":1,"currency":"PKR"}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerOrdersRevenueAnalytics) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"totalRevenue":1240,"currency":"PKR","deltaPercent":12.5,"points":[{"label":"mon","value":1200},{"label":"tue","value":1000},{"label":"wed","value":1500},{"label":"thu","value":2200},{"label":"fri","value":2000},{"label":"sat","value":4000},{"label":"sun","value":4200}]}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerOrdersRatingsAnalytics) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"averageRating":4.8,"reviewCount":128,"distribution":{"5":109,"4":13,"3":4,"2":1,"1":1}}}',
          200,
        ),
      );
    }
    return const Failure<http.Response>('test fallback');
  }

  @override
  Future<ApiResult<http.Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<http.Response>('test fallback');
  }

  @override
  Future<ApiResult<http.Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<http.Response>('test fallback');
  }

  @override
  Future<ApiResult<http.Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<http.Response>('test fallback');
  }

  @override
  void updateHeader(String token, String languageCode) {}
}
