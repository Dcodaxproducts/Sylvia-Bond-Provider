import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/core/theme/src/input_decoration_theme.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/service/business_info_service.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/controller/business_info_controller.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/view/business_info_screen.dart';
import 'package:sylvia_bond_provider/features/categories/data/model/models.dart';
import 'package:sylvia_bond_provider/features/categories/domain/service/category_service.dart';
import 'package:sylvia_bond_provider/features/categories/presentation/controller/category_controller.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _RecordingBusinessInfoService businessInfoService;
  late _RecordingAuthService authService;

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    businessInfoService = _RecordingBusinessInfoService();
    authService = _RecordingAuthService();
    Get.put<AuthController>(AuthController(authService: authService));
    Get.lazyPut<CategoryService>(() => const _FakeCategoryService());
    Get.lazyPut<CategoryController>(() => CategoryController(categoryService: Get.find()));
    Get.lazyPut<BusinessInfoService>(() => businessInfoService);
    Get.lazyPut<BusinessInfoController>(() => BusinessInfoController(businessInfoService: Get.find()));
  });

  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  testWidgets('business info screen edits full provider profile and submits changed values', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: BusinessInfoScreen()));
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('business_info_form')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('business_name_field')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('business_category_dropdown')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('store_address_section')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('business_hours_section')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('fulfillment_methods_section')), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey<String>('business_name_field')), 'Updated QA Store');
    await tester.enterText(find.byKey(const ValueKey<String>('legal_name_field')), 'Updated QA LLC');
    await tester.enterText(find.byKey(const ValueKey<String>('business_email_field')), 'ops@example.com');
    await tester.enterText(find.byKey(const ValueKey<String>('business_phone_field')), '+15550109999');

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('business_category_dropdown')),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey<String>('business_category_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Floral Studio').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('store_line1_field')),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const ValueKey<String>('store_line1_field')), '99 Market Street');
    await tester.enterText(find.byKey(const ValueKey<String>('store_city_field')), 'Lahore');
    await tester.enterText(find.byKey(const ValueKey<String>('store_country_field')), 'PK');

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('business_hour_monday_open_field')),
      360,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const ValueKey<String>('business_hour_monday_open_field')), '10:00');
    await tester.enterText(find.byKey(const ValueKey<String>('business_hour_monday_close_field')), '19:30');

    final InkWell deliveryMethod = tester.widget<InkWell>(
      find.byKey(const ValueKey<String>('fulfillment_method_DELIVERY')),
    );
    deliveryMethod.onTap!();
    final Switch autoAcceptSwitch = tester.widget<Switch>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('auto_accept_orders_switch')),
        matching: find.byType(Switch),
      ),
    );
    autoAcceptSwitch.onChanged!(true);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('business_info_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('business_info_update_warning_title'), findsOneWidget);
    expect(find.text('business_info_update_warning_subtitle'), findsOneWidget);
    expect(businessInfoService.updatedRequests, isEmpty);

    await tester.tap(find.text('business_info_update_warning_action'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(businessInfoService.updatedRequests, hasLength(1));
    expect(authService.clearSessionCount, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
    final BusinessInfoRequestModel request = businessInfoService.updatedRequests.single;
    expect(request.businessName, 'Updated QA Store');
    expect(request.legalName, 'Updated QA LLC');
    expect(request.businessCategoryId, 'category-2');
    expect(request.email, 'ops@example.com');
    expect(request.phone, '+15550109999');
    expect(request.storeAddress?.line1, '99 Market Street');
    expect(request.storeAddress?.city, 'Lahore');
    expect(request.storeAddress?.country, 'PK');
    expect(request.businessHours?.first.openTime, '10:00');
    expect(request.businessHours?.first.closeTime, '19:30');
    expect(request.fulfillmentMethods, <String>['PICKUP']);
    expect(request.autoAcceptOrders, isTrue);
  });

  testWidgets('business hours use neutral disabled fields without inner borders', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return const ToastificationWrapper(child: GetMaterialApp(home: BusinessInfoScreen()));
        },
      ),
    );
    await tester.pumpAndSettle();

    final TextFormField disabledTimeField = tester.widget<TextFormField>(
      find.byKey(const ValueKey<String>('business_hour_tuesday_open_field')),
    );
    final String textFieldSource = File('lib/core/widgets/textfield.dart').readAsStringSync();
    final OutlineInputBorder disabledThemeBorder =
        inputDecorationTheme(lightColors).disabledBorder! as OutlineInputBorder;

    expect(disabledTimeField.enabled, isFalse);
    expect(textFieldSource, contains('disabledBorder: InputBorder.none'));
    expect(disabledThemeBorder.borderSide.color, lightColors.divider);
    expect(disabledThemeBorder.borderSide.color, isNot(AppColors.primary));
  });
}

class _RecordingBusinessInfoService implements BusinessInfoService {
  final List<BusinessInfoRequestModel> updatedRequests = <BusinessInfoRequestModel>[];

  @override
  Future<BusinessInfoModel> getBusinessInfo() async {
    return const BusinessInfoModel(
      businessName: 'Shafique QA Provider Store',
      legalName: 'Shafique QA LLC',
      taxId: 'SHAFIQUE-QA-2026',
      businessCategoryId: 'category-1',
      categoryKey: 'Gift Supplier',
      email: 'shafiquecbl@gmail.com',
      phone: '+15550109237',
      businessAddress: '12 Test Market Street',
      serviceArea: 'Lahore',
      headquarters: 'Lahore HQ',
      website: 'https://gift.example.com',
      storeAddress: StoreAddressModel(
        line1: '12 Test Market Street',
        city: 'Lahore',
        state: 'Punjab',
        country: 'PK',
        postalCode: '54000',
      ),
      businessHours: <BusinessHourModel>[
        BusinessHourModel(day: 'MONDAY', isOpen: true, openTime: '09:00', closeTime: '18:00'),
      ],
      fulfillmentMethods: <String>['PICKUP', 'DELIVERY'],
      autoAcceptOrders: false,
      verificationRequired: false,
      approvalStatus: 'APPROVED',
      status: 'ACTIVE',
    );
  }

  @override
  Future<BusinessInfoModel?> updateBusinessInfo({required BusinessInfoRequestModel request}) async {
    updatedRequests.add(request);
    return (await getBusinessInfo()).copyWith(
      businessName: request.businessName,
      legalName: request.legalName,
      businessCategoryId: request.businessCategoryId,
      email: request.email,
      phone: request.phone,
      storeAddress: request.storeAddress,
      businessHours: request.businessHours,
      fulfillmentMethods: request.fulfillmentMethods,
      autoAcceptOrders: request.autoAcceptOrders,
    );
  }
}

class _RecordingAuthService implements AuthService {
  int clearSessionCount = 0;

  @override
  SessionModel? get currentSession => const SessionModel(accessToken: 'token');

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async => true;

  @override
  Future<void> clearSession() async {
    clearSessionCount += 1;
  }

  @override
  Future<bool> deleteAccount() async => true;

  @override
  Future<bool> deleteSession(String id) async => true;

  @override
  Future<bool> forgotPassword({required String email}) async => true;

  @override
  Future<List<SessionActivityModel>> getSessions() async => const <SessionActivityModel>[];

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async => null;

  @override
  Future<LoginResultModel> login({required String email, required String password}) async =>
      const LoginResultModel();

  @override
  Future<bool> logout() async => true;

  @override
  Future<bool> logoutAllSessions() async => true;

  @override
  Future<UserModel?> me() async => null;

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async {}

  @override
  Future<SessionModel?> refreshSession() async => null;

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async => null;

  @override
  Future<bool> resendOtp({required String email}) async => true;

  @override
  Future<bool> resendVerificationEmail({required String email}) async => true;

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async => true;

  @override
  Future<void> setRememberMe(bool value) async {}

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async => true;

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async => true;
}

class _FakeCategoryService implements CategoryService {
  const _FakeCategoryService();

  @override
  Future<List<BusinessCategoryModel>> getBusinessCategories({
    BusinessCategoryQueryModel query = const BusinessCategoryQueryModel(limit: 20, isActive: true),
  }) async {
    return const <BusinessCategoryModel>[
      BusinessCategoryModel(id: 'category-1', name: 'Gift Supplier'),
      BusinessCategoryModel(id: 'category-2', name: 'Floral Studio'),
    ];
  }
}
