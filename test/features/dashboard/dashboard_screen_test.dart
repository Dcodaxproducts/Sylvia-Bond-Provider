import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:http/http.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/features/dashboard/data/model/dashboard_models.dart';
import 'package:sylvia_bond_provider/features/dashboard/domain/binding/dashboard_binding.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/view/dashboard_screen.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/widgets/navigation/dashboard_bottom_nav_metrics.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/view/home_screen.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/summary/home_metric_card.dart';
import 'package:sylvia_bond_provider/features/home/presentation/widgets/summary/home_metric_grid.dart';
import 'package:sylvia_bond_provider/features/items/domain/binding/items_binding.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  tearDown(Get.reset);

  test('provider home actions use shared button wrappers', () {
    final String source = File(
      'lib/features/home/presentation/widgets/summary/home_action_row.dart',
    ).readAsStringSync();

    expect(source, contains('PrimaryOutlineButton('));
    expect(source, contains('PrimaryButton('));
    expect(source, isNot(contains('OutlinedButton.icon(')));
    expect(source, isNot(contains('ElevatedButton.icon(')));
  });

  test('dashboard tab headers use the shared notification action', () {
    final Map<String, String> tabSources = <String, String>{
      'items': File('lib/features/items/presentation/view/items_screen.dart').readAsStringSync(),
      'offers': File('lib/features/offers/presentation/view/offers_screen.dart').readAsStringSync(),
      'orders': File('lib/features/orders/presentation/widgets/orders_header.dart').readAsStringSync(),
      'settings': File(
        'lib/features/settings/presentation/widgets/hub/settings_tab_header.dart',
      ).readAsStringSync(),
    };

    for (final MapEntry<String, String> entry in tabSources.entries) {
      expect(
        entry.value.contains('DashboardNotificationButton') || entry.value.contains('DashboardTabHeader'),
        isTrue,
        reason: '${entry.key} header',
      );
      expect(entry.value, contains('${entry.key}_notification_button'), reason: '${entry.key} key');
    }
  });

  testWidgets('provider dashboard shows the post-login hub', (WidgetTester tester) async {
    DashboardBinding().dependencies();
    _registerFakeHome();
    Get.lazyPut<ApiClient>(() => _DashboardTestApiClient());
    ItemsBinding().dependencies();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const GetMaterialApp(home: DashboardScreen());
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final Scaffold scaffold = tester.widget<Scaffold>(
      find.byWidgetPredicate((Widget widget) => widget is Scaffold && widget.bottomNavigationBar != null),
    );
    expect(scaffold.extendBody, isTrue);
    expect(scaffold.bottomNavigationBar, isNotNull);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('home_screen')), findsOneWidget);

    final Finder pageScroll = find.byType(Scrollable).first;

    expect(find.text('dashboard_greeting'), findsOneWidget);
    expect(find.text('dashboard_business_name'), findsOneWidget);
    final Text businessName = tester.widget<Text>(find.text('dashboard_business_name'));
    expect(businessName.style?.fontWeight, FontWeight.w600);
    expect(find.text('operational_summary'), findsOneWidget);
    expect(find.text('dashboard_live_statistics'), findsWidgets);
    expect(find.text('add_item'), findsOneWidget);
    expect(find.text('create_offer'), findsOneWidget);
    final Text createOffer = tester.widget<Text>(find.text('create_offer'));
    expect(createOffer.style?.color, Colors.white);
    expect(tester.getSize(find.byType(ElevatedButton)).height, greaterThanOrEqualTo(48.sp));
    expect(find.text('todays_orders'), findsOneWidget);
    expect(find.text('pending_orders'), findsOneWidget);
    expect(tester.getSize(find.byType(HomeMetricCard).first).height, greaterThanOrEqualTo(148.sp));
    expect(HomeData.metrics[0].icon, Iconsax.bag_tick);
    expect(HomeData.metrics[1].icon, Iconsax.bag_timer);
    expect(HomeData.metrics[2].icon, Iconsax.ticket_discount);
    expect(HomeData.metrics[3].icon, Iconsax.briefcase);
    _expectNoBoxShadow(tester, find.byType(HomeMetricCard).first);

    await tester.scrollUntilVisible(find.text('active_offers'), 320, scrollable: pageScroll);
    expect(find.text('active_offers'), findsOneWidget);
    expect(find.text('total_items'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('performance'), 320, scrollable: pageScroll);
    expect(find.text('performance'), findsOneWidget);
    expect(find.text('weekly'), findsOneWidget);
    final double metricToChartGap =
        tester.getTopLeft(find.byKey(const ValueKey<String>('home_performance_card'))).dy -
        tester.getBottomLeft(find.byType(HomeMetricGrid)).dy;
    expect(metricToChartGap, closeTo(12.sp, 1));
    _expectNoBoxShadow(tester, find.byKey(const ValueKey<String>('home_performance_card')));

    await tester.scrollUntilVisible(find.text('recent_orders'), 320, scrollable: pageScroll);
    expect(find.text('recent_orders'), findsOneWidget);
    expect(find.text('see_all'), findsOneWidget);
    expect(find.text('nike_air_max_270'), findsOneWidget);
    expect(find.text('sony_wh_1000xm4'), findsOneWidget);

    final Finder dashboardNav = find.byKey(const ValueKey<String>('dashboard_bottom_nav'));
    expect(dashboardNav, findsOneWidget);
    _expectUserAppBottomNavStyle(tester, dashboardNav);
    expect(find.ancestor(of: dashboardNav, matching: find.byType(Scrollable)), findsNothing);
    expect(find.ancestor(of: dashboardNav, matching: find.byType(Positioned)), findsNothing);
    expect(find.text('nav_dashboard'), findsNothing);

    await tester.tap(
      find.descendant(of: dashboardNav, matching: find.byIcon(DashboardData.navItems[1].icon)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('home_screen')), findsNothing);
    expect(find.byKey(const ValueKey<String>('items_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('items_inventory_view')), findsOneWidget);
    expect(find.text('inventory'), findsOneWidget);
  });

  testWidgets('provider bottom nav respects iOS bottom safe area', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(size: Size(375, 812), padding: EdgeInsets.only(bottom: 34)),
              child: Scaffold(
                bottomNavigationBar: DashboardBottomNav(
                  items: DashboardData.navItems,
                  selectedIndex: 0,
                  onTap: (_) {},
                ),
              ),
            ),
          );
        },
      ),
    );

    final Container nav = tester.widget<Container>(
      find.byKey(const ValueKey<String>('dashboard_bottom_nav')),
    );
    expect(nav.margin, DashboardBottomNavMetrics.margin(tester.element(find.byType(DashboardBottomNav))));
  });
}

class _DashboardTestApiClient implements ApiClient {
  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async {
    return const Failure<Response>('offline');
  }

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    return const Failure<Response>('offline');
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<Response>('offline');
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<Response>('offline');
  }

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<Response>('offline');
  }

  @override
  void updateHeader(String token, String languageCode) {}
}

void _registerFakeHome() {
  Get.lazyPut<HomeController>(() => HomeController(homeService: const _FakeHomeService()));
}

class _FakeHomeService implements HomeService {
  const _FakeHomeService();

  @override
  Future<HomeDashboardModel> getDashboard() async => const HomeDashboardModel(
    provider: HomeProviderModel(businessName: 'dashboard_business_name'),
    operationalSummary: HomeOperationalSummaryModel(
      todayOrders: 24,
      pendingOrders: 12,
      activeOffers: 5,
      totalItems: 128,
      todayOrdersBadge: '+12%',
    ),
    performance: HomePerformanceModel(
      range: 'WEEKLY',
      labels: <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      values: <double>[20, 32, 28, 52, 48, 50, 70],
      currency: r'$',
    ),
    recentOrders: <HomeRecentOrderModel>[
      HomeRecentOrderModel(
        titleKey: 'nike_air_max_270',
        metaKey: 'nike_air_order_meta',
        amount: r'$120.00',
        statusKey: 'paid',
        badgeLabel: 'N',
        thumbnailIcon: Iconsax.shopping_bag,
        statusColor: Color(0xFF16A34A),
        accentColor: AppColors.primary,
      ),
      HomeRecentOrderModel(
        titleKey: 'sony_wh_1000xm4',
        metaKey: 'sony_order_meta',
        amount: r'$120.00',
        statusKey: 'pending',
        badgeLabel: 'S',
        thumbnailIcon: Iconsax.headphone,
        statusColor: Color(0xFFEA580C),
        accentColor: AppColors.primary,
      ),
    ],
  );
}

void _expectNoBoxShadow(WidgetTester tester, Finder root) {
  final Widget rootWidget = tester.widget<Widget>(root);
  final Container container = rootWidget is Container
      ? rootWidget
      : tester.widget<Container>(find.descendant(of: root, matching: find.byType(Container)).first);
  final Decoration? decoration = container.decoration;
  expect(decoration, isA<BoxDecoration>());
  final BoxDecoration boxDecoration = decoration! as BoxDecoration;
  expect(boxDecoration.boxShadow, isNull);
}

void _expectUserAppBottomNavStyle(WidgetTester tester, Finder root) {
  final Container nav = tester.widget<Container>(root);
  final BoxDecoration decoration = nav.decoration! as BoxDecoration;
  expect(nav.constraints?.maxHeight, closeTo(70.sp, 0.1));
  expect(decoration.border, isNull);
  expect(decoration.borderRadius, AppRadius.r100);
  expect(decoration.boxShadow, AppColors.primaryShadow);

  final Finder navItemContainers = find.descendant(
    of: root,
    matching: find.byWidgetPredicate((Widget widget) {
      if (widget is! Container) {
        return false;
      }
      final Decoration? decoration = widget.decoration;
      return decoration is BoxDecoration && decoration.shape == BoxShape.circle;
    }),
  );
  expect(navItemContainers, findsNWidgets(DashboardData.navItems.length));
  expect(tester.getSize(navItemContainers.first), Size(41.sp, 41.sp));
}
