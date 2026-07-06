import 'dart:convert';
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
import 'package:sylvia_bond_provider/core/widgets/primary_button.dart';
import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/domain/binding/orders_binding.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/controller/orders_controller.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/view/orders_screen.dart';
import 'package:sylvia_bond_provider/features/orders/presentation/widgets/order_status_filter_tabs.dart';
import 'package:sylvia_bond_provider/features/dashboard/data/model/dashboard_models.dart';
import 'package:sylvia_bond_provider/features/dashboard/domain/binding/dashboard_binding.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/view/dashboard_screen.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/notifications/data/enum/notification_type.dart';
import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/service/notifications_service.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/view/notifications_screen.dart';

import '../../fixtures/provider_sample_data.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    _registerFailingApiClient();
    OrdersBinding().dependencies();
  });
  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('orders feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/orders/data/enum/assigned_order_status.dart',
      'lib/features/orders/data/enum/order_checklist_field.dart',
      'lib/features/orders/data/model/models.dart',
      'lib/features/orders/data/model/assigned_order_model.dart',
      'lib/features/orders/data/model/assigned_order_summary_model.dart',
      'lib/features/orders/data/model/order_list_model.dart',
      'lib/features/orders/data/model/order_query_model.dart',
      'lib/features/orders/data/model/order_action_request_model.dart',
      'lib/features/orders/data/model/order_action_result_model.dart',
      'lib/features/orders/data/model/order_checklist_model.dart',
      'lib/features/orders/data/model/order_reject_reason_model.dart',
      'lib/features/orders/data/model/order_details_model.dart',
      'lib/features/orders/data/model/order_notification_model.dart',
      'lib/features/orders/data/repository/orders_repo.dart',
      'lib/features/orders/data/repository/orders_repo_impl.dart',
      'lib/features/orders/domain/service/orders_service.dart',
      'lib/features/orders/domain/service/orders_service_impl.dart',
      'lib/features/orders/domain/binding/orders_binding.dart',
      'lib/features/orders/presentation/controller/orders_controller.dart',
      'lib/features/orders/presentation/mixin/order_actions_mixin.dart',
      'lib/features/orders/presentation/mixin/order_checklist_mixin.dart',
      'lib/features/orders/presentation/view/order_details_screen.dart',
      'lib/features/orders/presentation/view/order_notifications_screen.dart',
      'lib/features/orders/presentation/widgets/actions/order_action_sheet.dart',
      'lib/features/orders/presentation/widgets/actions/order_reject_reason_sheet.dart',
      'lib/features/orders/presentation/widgets/details/order_checklist_card.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    expect(File('lib/features/orders/data/model/assigned_order_models.dart').existsSync(), isFalse);
    expect(File('lib/features/orders/data/model/order_details_models.dart').existsSync(), isFalse);
    expect(File('lib/features/orders/data/model/order_notification_models.dart').existsSync(), isFalse);
    expect(Directory('lib/features/orders/data/model/dummy').existsSync(), isFalse);

    final String bindingSource = File(
      'lib/features/orders/domain/binding/orders_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/orders/presentation/controller/orders_controller.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<OrdersRepo>'));
    expect(bindingSource, contains('Get.lazyPut<OrdersService>'));
    expect(bindingSource, contains('OrdersController(ordersService: Get.find())'));
    expect(controllerSource, contains('final OrdersService ordersService'));
    expect(controllerSource, isNot(contains('TextEditingController')));
    expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
  });

  test('orders screen uses real controls and app wrappers', () {
    final String screenSource = File(
      'lib/features/orders/presentation/view/orders_screen.dart',
    ).readAsStringSync();
    final String cardSource = File(
      'lib/features/orders/presentation/widgets/assigned_order_card.dart',
    ).readAsStringSync();
    final String avatarSource = File(
      'lib/features/orders/presentation/widgets/order_item_avatar_row.dart',
    ).readAsStringSync();
    final String listSource = File(
      'lib/features/orders/presentation/widgets/assigned_orders_list_view.dart',
    ).readAsStringSync();
    final String filterSource = File(
      'lib/features/orders/presentation/widgets/order_status_filter_tabs.dart',
    ).readAsStringSync();
    final String summarySource = File(
      'lib/features/orders/presentation/widgets/orders_summary_grid.dart',
    ).readAsStringSync();
    final String headerSource = File(
      'lib/features/orders/presentation/widgets/orders_header.dart',
    ).readAsStringSync();
    final String fulfillmentSource = File(
      'lib/features/orders/presentation/widgets/details/order_fulfillment_card.dart',
    ).readAsStringSync();

    expect(screenSource, isNot(contains('PrimaryFAB(')));
    expect(headerSource, contains('DashboardTabHeader'));
    expect(headerSource, contains('orders_notification_button'));
    expect(headerSource, isNot(contains('NotificationType.order')));
    expect(headerSource, isNot(contains('AppRouteHeader')));
    expect(listSource, contains('GetBuilder<OrdersController>'));
    expect(listSource, contains('visibleOrders'));
    expect(filterSource, contains('AppFilterTabs<AssignedOrderStatus>'));
    expect(filterSource, isNot(contains('ChoiceChip')));
    expect(cardSource, contains('PrimaryButton('));
    expect(cardSource, contains('OrderDetailsScreen'));
    expect(cardSource, contains('AppNav.push'));
    expect(cardSource, contains("text: 'process_arrow'"));
    expect(cardSource, contains('minimumSize: WidgetStatePropertyAll'));
    expect(cardSource, contains('shape: WidgetStatePropertyAll(AppRadius.r100Shape)'));
    expect(cardSource, contains('borderRadius: AppRadius.r16'));
    expect(cardSource, isNot(contains('borderRadius: AppRadius.r24')));
    expect(summarySource, contains('borderRadius: AppRadius.r16'));
    expect(fulfillmentSource, contains('dropdownColor: context.theme.cardColor'));
    expect(fulfillmentSource, contains('fillColor: const Color(0xFFF8FAFC)'));
    expect(avatarSource, contains('AppImage('));
    expect(avatarSource, contains('BoxShape.circle'));
    expect(cardSource, isNot(contains('ElevatedButton(')));
  });

  test('orders controller filters loaded orders without mutating failed actions', () async {
    final OrdersController controller = OrdersController.find;
    await controller.loadOrders();

    expect(controller.orders.length, 3);
    expect(controller.selectedStatus, AssignedOrderStatus.pending);
    expect(controller.filteredOrders.length, 1);
    expect(controller.filteredOrders.first.idKey, 'order_10293');

    controller.selectStatus(AssignedOrderStatus.processing);
    expect(controller.filteredOrders.map((AssignedOrderModel order) => order.idKey), <String>[
      'order_10292',
      'order_10291',
    ]);

    controller.selectStatus(AssignedOrderStatus.pending);
    await controller.processOrder('order_10293');
    expect(controller.filteredOrders.map((AssignedOrderModel order) => order.idKey), contains('order_10293'));
  });

  testWidgets('orders screen shows assigned orders and status filters', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              OrdersBinding().dependencies();
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('orders_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('orders_list_view')), findsOneWidget);
    expect(find.text('orders'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('orders_notification_button')), findsOneWidget);
    expect(find.byType(OrderStatusFilterTabs), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(AssignedOrderStatus.values.length));
    expect(find.text('pending'), findsWidgets);
    expect(find.text('processing'), findsWidgets);
    expect(find.text('shipped'), findsOneWidget);
    expect(find.text('completed'), findsOneWidget);
    expect(find.text('todays_volume'), findsOneWidget);
    expect(find.text('24 Orders'), findsOneWidget);
    expect(find.text('revenue'), findsOneWidget);
    expect(find.text(r'$ 1,240.50'), findsOneWidget);
    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_10293'), 320, scrollable: listScroll);
    expect(find.text('order_10293'), findsOneWidget);
    final Container orderCard = tester.widget<Container>(
      find.byKey(const ValueKey<String>('assigned_order_order_10293')),
    );
    final BoxDecoration orderCardDecoration = orderCard.decoration! as BoxDecoration;
    expect(orderCardDecoration.borderRadius, AppRadius.r16);
    await tester.scrollUntilVisible(find.text('order_10292'), 320, scrollable: listScroll);
    expect(find.text('order_10292'), findsOneWidget);
    final Finder detailsButtonFinder = find.ancestor(
      of: find.text('details'),
      matching: find.byType(TextButton),
    );
    expect(tester.getSize(detailsButtonFinder.first), Size(112.sp, 43.sp));
    final TextButton detailsButton = tester.widget<TextButton>(detailsButtonFinder.first);
    final ButtonStyle? detailsStyle = detailsButton.style;
    expect(detailsStyle?.backgroundColor?.resolve(<WidgetState>{}), const Color(0xFFF1F5F9));
    final Text detailsText = tester.widget<Text>(find.text('details').first);
    expect(detailsText.style?.fontSize, 16);
    await tester.scrollUntilVisible(find.text('order_10291'), 320, scrollable: listScroll);
    expect(find.text('order_10291'), findsOneWidget);
    expect(find.text('MI'), findsWidgets);

    final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.floatingActionButton, isNull);
    expect(find.byKey(const ValueKey<String>('orders_barcode_button')), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('orders_filter_processing')),
      -320,
      scrollable: listScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('orders_filter_processing')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('order_10292'), 320, scrollable: listScroll);
    expect(find.text('order_10293'), findsNothing);
    expect(find.text('order_10292'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('order_10291'), 320, scrollable: listScroll);
    expect(find.text('order_10291'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('orders_filter_pending')),
      -320,
      scrollable: listScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('orders_filter_pending')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('order_10293'), 320, scrollable: listScroll);
    expect(find.text('order_10293'), findsOneWidget);
    final PrimaryButton processButton = tester.widget<PrimaryButton>(find.byType(PrimaryButton).first);
    expect(processButton.onPressed, isNotNull);
    expect(processButton.text, 'process_arrow');
    expect(tester.getSize(find.byType(PrimaryButton).first), Size(123.sp, 43.sp));
    expect(processButton.style?.elevation?.resolve(<WidgetState>{}), 0);
    expect(processButton.style?.shadowColor?.resolve(<WidgetState>{}), Colors.transparent);
  });

  testWidgets('orders notification button opens notifications route', (WidgetTester tester) async {
    final _FakeNotificationsService notificationsService = _FakeNotificationsService();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              OrdersBinding().dependencies();
              Get.put<NotificationsController>(
                NotificationsController(notificationsService: notificationsService),
              );
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('orders_notification_button')));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('notifications_screen')), findsOneWidget);
    expect(find.text('notifications'), findsWidgets);
    expect(notificationsService.lastQuery?.type, isNull);
    expect(find.text('New order assigned'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('orders tab has no route back button or scanner placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              OrdersBinding().dependencies();
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('orders_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('orders_tab_back_button')), findsNothing);
    expect(find.byKey(const ValueKey<String>('orders_barcode_button')), findsNothing);
    final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.floatingActionButton, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('process action opens order action sheet and submits accept action', (
    WidgetTester tester,
  ) async {
    final _OrdersActionApiClient apiClient = _OrdersActionApiClient();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _replaceApiClient(apiClient);
              OrdersBinding().dependencies();
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_10293'), 320, scrollable: listScroll);
    await tester.tap(find.byType(PrimaryButton).first);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('order_action_sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('order_action_accept_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('order_action_accept_button')));
    await tester.pumpAndSettle();
    expect(
      apiClient.postRequests,
      contains(
        const _BodyRequest('${Endpoints.providerOrders}/order_10293/action', <String, dynamic>{
          'action': 'ACCEPT',
          'comment': 'Order accepted.',
          'notifyCustomer': true,
        }),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('process action opens reject reason sheet and submits reject action', (
    WidgetTester tester,
  ) async {
    final _OrdersActionApiClient apiClient = _OrdersActionApiClient();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _replaceApiClient(apiClient);
              OrdersBinding().dependencies();
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_10293'), 320, scrollable: listScroll);
    await tester.tap(find.byType(PrimaryButton).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('order_action_reject_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('order_reject_reason_sheet')), findsOneWidget);
    expect(apiClient.getRequests, contains(const _GetRequest(Endpoints.providerOrdersRejectReasons, null)));
    await tester.tap(find.byKey(const ValueKey<String>('order_reject_reason_OUT_OF_STOCK')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('order_reject_submit_button')));
    await tester.pumpAndSettle();
    expect(
      apiClient.postRequests,
      contains(
        const _BodyRequest('${Endpoints.providerOrders}/order_10293/action', <String, dynamic>{
          'action': 'REJECT',
          'reason': 'OUT_OF_STOCK',
          'comment': 'Out of Stock',
          'notifyCustomer': true,
        }),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('details action opens route with action sheet and checklist updates', (
    WidgetTester tester,
  ) async {
    final _OrdersActionApiClient apiClient = _OrdersActionApiClient();
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _replaceApiClient(apiClient);
              OrdersBinding().dependencies();
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_10292'), 320, scrollable: listScroll);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey<String>('assigned_order_order_10292')),
        matching: find.text('details'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('order_details_screen')), findsOneWidget);
    expect(find.text('order_details'), findsOneWidget);
    expect(find.text('order_10292'), findsOneWidget);
    final Text orderIdText = tester.widget<Text>(find.text('order_10292'));
    expect(orderIdText.style?.fontWeight, FontWeight.w500);
    expect(find.text('manage_fulfillment'), findsOneWidget);
    final DropdownButtonFormField<AssignedOrderStatus> statusDropdown = tester
        .widget<DropdownButtonFormField<AssignedOrderStatus>>(
          find.byKey(const ValueKey<String>('order_status_dropdown')),
        );
    expect(statusDropdown.decoration.fillColor, const Color(0xFFF8FAFC));
    final Text manageFulfillmentText = tester.widget<Text>(find.text('manage_fulfillment'));
    expect(manageFulfillmentText.style?.fontWeight, FontWeight.w400);
    final Finder detailsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('tracking_timeline'), 220, scrollable: detailsScroll);
    expect(find.text('tracking_timeline'), findsOneWidget);
    final Text timelineTitle = tester.widget<Text>(find.text('tracking_timeline'));
    expect(timelineTitle.style?.fontWeight, FontWeight.w500);
    await tester.scrollUntilVisible(find.text('items_count_3'), 220, scrollable: detailsScroll);
    expect(find.text('items_count_3'), findsOneWidget);
    final Text itemsTitle = tester.widget<Text>(find.text('items_count_3'));
    expect(itemsTitle.style?.fontWeight, FontWeight.w500);
    await tester.scrollUntilVisible(find.text('speed_runner_neo'), 220, scrollable: detailsScroll);
    final Text firstItemTitle = tester.widget<Text>(find.text('speed_runner_neo'));
    expect(firstItemTitle.style?.fontWeight, FontWeight.w500);
    expect(find.text('total_amount'), findsOneWidget);
    final Text totalAmountText = tester.widget<Text>(find.text('total_amount'));
    expect(totalAmountText.style?.fontWeight, FontWeight.w600);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('order_checklist_card')),
      220,
      scrollable: detailsScroll,
    );
    expect(find.byKey(const ValueKey<String>('order_checklist_card')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('order_checklist_itemsPacked')));
    await tester.pumpAndSettle();
    expect(
      apiClient.patchRequests,
      contains(
        const _BodyRequest('${Endpoints.providerOrders}/provider-order-1/checklist', <String, dynamic>{
          'itemsPacked': true,
          'giftMessageAttached': true,
          'addressVerified': true,
          'customerContactChecked': false,
          'readyForCourier': false,
        }),
      ),
    );
    await tester.drag(detailsScroll, Offset(0, 700.sp));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('order_details_more_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('order_details_more_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('order_action_sheet')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('details checklist shows retry state when checklist api fails', (WidgetTester tester) async {
    final _OrdersActionApiClient apiClient = _OrdersActionApiClient(failChecklist: true);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _replaceApiClient(apiClient);
              OrdersBinding().dependencies();
            }),
            home: const OrdersScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_10292'), 320, scrollable: listScroll);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey<String>('assigned_order_order_10292')),
        matching: find.text('details'),
      ),
    );
    await tester.pumpAndSettle();

    final Finder detailsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('order_checklist_error')),
      220,
      scrollable: detailsScroll,
    );
    expect(find.byKey(const ValueKey<String>('order_checklist_error')), findsOneWidget);
    expect(find.text('order_checklist_unavailable'), findsOneWidget);
    final PrimaryOutlineButton retryButton = tester.widget<PrimaryOutlineButton>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('order_checklist_error')),
        matching: find.byType(PrimaryOutlineButton),
      ),
    );
    expect(retryButton.onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard renders orders tab without action overflow', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              _registerFailingApiClient();
              OrdersBinding().dependencies();
              DashboardBinding().dependencies();
              _registerFakeHome();
            }),
            home: const DashboardScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder dashboardNav = find.byKey(const ValueKey<String>('dashboard_bottom_nav'));
    await tester.tap(
      find.descendant(of: dashboardNav, matching: find.byIcon(DashboardData.navItems[2].icon)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('orders_screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
    final Finder listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('order_10293'), 320, scrollable: listScroll);
    expect(find.byType(PrimaryButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _registerFakeHome() {
  Get.lazyPut<HomeController>(() => HomeController(homeService: const _FakeHomeService()));
}

void _registerFailingApiClient() {
  if (Get.isRegistered<ApiClient>()) return;
  Get.lazyPut<ApiClient>(() => _FailingApiClient());
}

void _replaceApiClient(ApiClient apiClient) {
  if (Get.isRegistered<ApiClient>()) {
    Get.delete<ApiClient>(force: true);
  }
  Get.lazyPut<ApiClient>(() => apiClient);
}

class _FakeHomeService implements HomeService {
  const _FakeHomeService();

  @override
  Future<HomeDashboardModel> getDashboard() async => HomeDashboardModel.empty();
}

class _FakeNotificationsService implements NotificationsService {
  NotificationQueryModel? lastQuery;

  @override
  Future<NotificationListModel> getNotifications({required NotificationQueryModel query}) async {
    lastQuery = query;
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
      ],
      page: 1,
      limit: 10,
      total: 1,
      totalPages: 1,
    );
  }

  @override
  Future<NotificationSummaryModel> getNotificationSummary() async => const NotificationSummaryModel(
    total: 1,
    unread: 1,
    byType: <NotificationType, int>{NotificationType.order: 1},
  );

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

class _OrdersActionApiClient implements ApiClient {
  final bool failChecklist;
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];

  _OrdersActionApiClient({this.failChecklist = false});

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<http.Response>> delete(String url, {Map<String, String>? headers}) async {
    return const Failure<http.Response>('unused');
  }

  @override
  Future<ApiResult<http.Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
    if (uri == Endpoints.providerOrders) {
      return Success<http.Response>(http.Response(_ordersEnvelopeFromFixture(), 200));
    }
    if (uri == Endpoints.providerOrdersSummary) {
      return Success<http.Response>(http.Response(_summaryEnvelopeFromFixture(), 200));
    }
    if (uri == Endpoints.providerOrdersRejectReasons) {
      return Success<http.Response>(
        http.Response(
          jsonEncode(<String, dynamic>{
            'success': true,
            'data': <Map<String, dynamic>>[
              <String, dynamic>{'key': 'OUT_OF_STOCK', 'label': 'Out of Stock'},
              <String, dynamic>{'key': 'OTHER', 'label': 'Other'},
            ],
          }),
          200,
        ),
      );
    }
    if (uri == '${Endpoints.providerOrders}/order_10292' ||
        uri == '${Endpoints.providerOrders}/provider-order-1') {
      return Success<http.Response>(http.Response(_detailsEnvelope(), 200));
    }
    if (uri == '${Endpoints.providerOrders}/provider-order-1/timeline') {
      return Success<http.Response>(http.Response(_timelineEnvelope(), 200));
    }
    if (uri == '${Endpoints.providerOrders}/provider-order-1/checklist') {
      if (failChecklist) {
        return const Failure<http.Response>('test fallback');
      }
      return Success<http.Response>(http.Response(_checklistEnvelope(itemsPacked: false), 200));
    }
    return const Failure<http.Response>('test fallback');
  }

  @override
  Future<ApiResult<http.Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    if (url == '${Endpoints.providerOrders}/provider-order-1/checklist') {
      return Success<http.Response>(http.Response(_checklistEnvelope(itemsPacked: true), 200));
    }
    return const Failure<http.Response>('test fallback');
  }

  @override
  Future<ApiResult<http.Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_BodyRequest(url, body));
    return Success<http.Response>(
      http.Response(
        jsonEncode(<String, dynamic>{
          'success': true,
          'data': <String, dynamic>{
            'id': url.contains('provider-order-1') ? 'provider-order-1' : 'order_10293',
            'status': body['status'] ?? (body['action'] == 'ACCEPT' ? 'ACCEPTED' : 'REJECTED'),
            'orderNumber': url.contains('provider-order-1') ? 'order_10292' : 'order_10293',
          },
        }),
        200,
      ),
    );
  }

  @override
  Future<ApiResult<http.Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    return const Failure<http.Response>('unused');
  }

  @override
  void updateHeader(String token, String languageCode) {}
}

String _detailsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'provider-order-1',
      'orderId': 'order-1',
      'orderNumber': 'order_10292',
      'status': 'PROCESSING',
      'customer': <String, dynamic>{'name': 'Alex Thompson', 'phone': '+15550123'},
      'items': <Map<String, dynamic>>[
        <String, dynamic>{'name': 'speed_runner_neo', 'quantity': 1, 'amount': 125, 'currency': r'$'},
        <String, dynamic>{'name': 'gift_wrap', 'quantity': 1, 'amount': 12, 'currency': r'$'},
        <String, dynamic>{'name': 'delivery_card', 'quantity': 1, 'amount': 5, 'currency': r'$'},
      ],
      'subtotal': 245,
      'shipping': 0,
      'total': 245,
      'currency': r'$',
      'createdAt': '2026-10-24T10:30:00.000Z',
    },
  });
}

String _timelineEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'title': 'timeline_ordered',
        'description': 'timeline_ordered_meta',
        'completed': true,
      },
      <String, dynamic>{'title': 'timeline_packed', 'description': 'timeline_packed_meta', 'active': true},
    ],
  });
}

String _checklistEnvelope({required bool itemsPacked}) {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'itemsPacked': itemsPacked,
      'giftMessageAttached': true,
      'addressVerified': true,
      'customerContactChecked': false,
      'readyForCourier': false,
    },
  });
}

String _ordersEnvelopeFromFixture() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': AssignedOrdersData.orders
        .map(
          (AssignedOrderModel order) => <String, dynamic>{
            if (order.id.isNotEmpty) 'id': order.id,
            'orderNumber': order.idKey,
            'status': order.rawStatus,
            'itemPreview': <Map<String, dynamic>>[
              <String, dynamic>{'name': order.primaryItemKey},
            ],
            'itemCount': order.extraItemsCount + 1,
            'totalPayout': _amountNumber(order.amount),
            'currency': r'$',
            'receivedAgoText': order.metaKey,
          },
        )
        .toList(growable: false),
    'meta': <String, dynamic>{
      'page': 1,
      'limit': AssignedOrdersData.orders.length,
      'total': AssignedOrdersData.orders.length,
      'totalPages': 1,
    },
  });
}

String _summaryEnvelopeFromFixture() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{'todayOrderCount': 24, 'todayRevenue': 1240.5, 'currency': r'$'},
  });
}

double _amountNumber(String amount) {
  final String normalized = amount.replaceAll(RegExp(r'[^0-9.]'), '');
  return double.tryParse(normalized) ?? 0;
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) {
    return other is _GetRequest && other.uri == uri && _stringMapEquals(other.queryParams, queryParams);
  }

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => 'GET $uri $queryParams';
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) {
    return other is _BodyRequest && other.uri == uri && _dynamicMapEquals(other.body, body);
  }

  @override
  int get hashCode => Object.hash(uri, body);

  @override
  String toString() => '$uri $body';
}

bool _stringMapEquals(Map<String, String>? left, Map<String, String>? right) {
  if (identical(left, right)) return true;
  if (left == null || right == null || left.length != right.length) return false;
  for (final MapEntry<String, String> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}

bool _dynamicMapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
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
    if (uri == Endpoints.providerOrders) {
      return Success<http.Response>(http.Response(_ordersEnvelopeFromFixture(), 200));
    }
    if (uri == Endpoints.providerOrdersSummary) {
      return Success<http.Response>(http.Response(_summaryEnvelopeFromFixture(), 200));
    }
    if (uri == '${Endpoints.providerOrders}/order_10292') {
      return Success<http.Response>(http.Response(_detailsEnvelope(), 200));
    }
    if (uri == '${Endpoints.providerOrders}/provider-order-1/timeline') {
      return Success<http.Response>(http.Response(_timelineEnvelope(), 200));
    }
    if (uri == '${Endpoints.providerOrders}/provider-order-1/checklist') {
      return Success<http.Response>(http.Response(_checklistEnvelope(itemsPacked: false), 200));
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
