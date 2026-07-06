import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/home/presentation/view/home_screen.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('home shows initial shimmer instead of dummy dashboard while loading', (
    WidgetTester tester,
  ) async {
    final _PendingHomeService homeService = _PendingHomeService();
    Get.lazyPut<HomeController>(() => HomeController(homeService: homeService));

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) => GetMaterialApp(
          home: HomeScreen(onAddItem: () {}, onCreateOffer: () {}, onSeeAllOrders: () {}),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('home_initial_shimmer')), findsOneWidget);
    expect(find.text('dashboard_business_name'), findsNothing);

    homeService.complete(
      HomeDashboardModel.empty().copyWith(provider: const HomeProviderModel(businessName: 'Live Store')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('home_initial_shimmer')), findsNothing);
    expect(find.text('Live Store'), findsOneWidget);
  });
}

class _PendingHomeService implements HomeService {
  final Completer<HomeDashboardModel> _completer = Completer<HomeDashboardModel>();

  @override
  Future<HomeDashboardModel> getDashboard() => _completer.future;

  void complete(HomeDashboardModel dashboard) {
    _completer.complete(dashboard);
  }
}
