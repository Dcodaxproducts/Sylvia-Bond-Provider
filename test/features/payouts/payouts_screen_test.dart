import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/core/widgets/primary_button.dart';
import 'package:sylvia_bond_provider/core/widgets/textfield.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/domain/binding/payouts_binding.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/add_payout_method_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/earnings_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_history_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_method_detail_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_methods_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/request_payout_screen.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/settings/domain/binding/settings_binding.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/settings_screen.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _PayoutsTestApiClient apiClient;

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    apiClient = _PayoutsTestApiClient();
    Get.lazyPut<ApiClient>(() => apiClient);
    Get.lazyPut<AuthController>(() => AuthController(authService: const _NoopAuthService()));
    Get.lazyPut<ProfileController>(() => ProfileController(profileService: const _FakeProfileService()));
    PayoutsBinding().dependencies();
  });

  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('payouts feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/payouts/data/enum/payout_status.dart',
      'lib/features/payouts/data/model/models.dart',
      'lib/features/payouts/data/model/data_model.dart',
      'lib/features/payouts/data/model/method_model.dart',
      'lib/features/payouts/data/model/history_model.dart',
      'lib/features/payouts/data/model/query_model.dart',
      'lib/features/payouts/data/model/request_model.dart',
      'lib/features/payouts/data/model/preview_model.dart',
      'lib/features/payouts/data/model/earnings_query_model.dart',
      'lib/features/payouts/data/model/earnings_summary_model.dart',
      'lib/features/payouts/data/model/earnings_chart_model.dart',
      'lib/features/payouts/data/model/earnings_ledger_model.dart',
      'lib/features/payouts/data/repository/payouts_repo.dart',
      'lib/features/payouts/data/repository/payouts_repo_impl.dart',
      'lib/features/payouts/domain/service/payouts_service.dart',
      'lib/features/payouts/domain/service/payouts_service_impl.dart',
      'lib/features/payouts/domain/binding/payouts_binding.dart',
      'lib/features/payouts/presentation/controller/payouts_controller.dart',
      'lib/features/payouts/presentation/mixin/payout_preview_mixin.dart',
      'lib/features/payouts/presentation/mixin/payout_method_actions_mixin.dart',
      'lib/features/payouts/presentation/view/earnings_screen.dart',
      'lib/features/payouts/presentation/view/payout_methods_screen.dart',
      'lib/features/payouts/presentation/view/payout_method_detail_screen.dart',
      'lib/features/payouts/presentation/view/add_payout_method_screen.dart',
      'lib/features/payouts/presentation/view/request_payout_screen.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String bindingSource = File(
      'lib/features/payouts/domain/binding/payouts_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/payouts/presentation/controller/payouts_controller.dart',
    ).readAsStringSync();
    final String settingsSource = File(
      'lib/features/settings/presentation/view/settings_screen.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<PayoutsRepo>'));
    expect(bindingSource, contains('Get.lazyPut<PayoutsService>'));
    expect(bindingSource, contains('PayoutsController(payoutsService: Get.find())'));
    expect(controllerSource, contains('final PayoutsService payoutsService'));
    expect(controllerSource, isNot(contains('TextEditingController')));
    expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
    expect(settingsSource, contains("case 'earnings':"));
    expect(settingsSource, contains('AppNav.push(const EarningsScreen())'));
    expect(settingsSource, contains("case 'payout_methods':"));
    expect(settingsSource, contains('AppNav.push(const PayoutMethodsScreen())'));
  });

  test('payouts controller exposes loaded balances, selected method, and history data', () async {
    final PayoutsController controller = PayoutsController.find;
    await controller.loadPayouts();

    expect(controller.data.totalBalance, r'$1,240.50');
    expect(controller.data.giftCredits, r'$350.00');
    expect(controller.data.availableForPayout, r'$1,205.00');
    expect(controller.selectedMethod.titleKey, 'chase_bank_personal');
    expect(controller.data.history.length, 5);
    expect(controller.data.history.first.status, PayoutStatus.completed);

    controller.selectMethod('method_wells');
    expect(controller.selectedMethod.id, 'method_wells');

    controller.selectHistoryFilter(PayoutStatus.failed);
    expect(
      controller.visibleHistory.every((PayoutHistoryModel payout) => payout.status == PayoutStatus.failed),
      isTrue,
    );
  });

  testWidgets('earnings screen matches payout entry structure and opens request payout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: PayoutsBinding(), home: const EarningsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('earnings_screen')), findsOneWidget);
    expect(find.text('earnings'), findsWidgets);
    expect(find.text(r'$1,240.50'), findsOneWidget);
    expect(find.text('total_earnings'), findsOneWidget);
    expect(find.text(r'$12,450.80'), findsOneWidget);
    expect(find.text('available_for_payout'), findsOneWidget);

    final Finder scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('request_payout'), 220, scrollable: scroll);
    expect(find.text('request_payout'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('payout_daily_earnings_chart')),
      220,
      scrollable: scroll,
    );
    expect(find.byKey(const ValueKey<String>('payout_daily_earnings_chart')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('payout_method'), 260, scrollable: scroll);
    expect(find.text('chase_bank_personal'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('recent_payouts'), 260, scrollable: scroll);
    expect(find.text('payout_to_bank'), findsWidgets);

    await tester.scrollUntilVisible(find.text('request_payout'), -320, scrollable: scroll);
    await tester.tap(find.text('request_payout'));
    await tester.pumpAndSettle();
    expect(find.byType(RequestPayoutScreen), findsOneWidget);
  });

  testWidgets('payout methods screen shows saved methods and opens add method form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: PayoutsBinding(), home: const PayoutMethodsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('payout_methods_screen')), findsOneWidget);
    expect(find.text('payment_method'), findsOneWidget);
    expect(find.text('primary_method'), findsOneWidget);
    expect(find.text('chase_bank_personal'), findsOneWidget);

    final Container primaryCard = tester.widget<Container>(
      find.byKey(const ValueKey<String>('payout_method_method_chase')),
    );
    final BoxDecoration primaryDecoration = primaryCard.decoration! as BoxDecoration;
    expect(primaryDecoration.borderRadius, AppRadius.r16);

    await tester.scrollUntilVisible(
      find.text('secure_encrypted'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('secure_encrypted'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('add_method'), -220, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('add_method'));
    await tester.pumpAndSettle();
    expect(find.byType(AddPayoutMethodScreen), findsOneWidget);
    expect(find.byType(CustomTextField), findsWidgets);
    expect(find.text('link_bank_account'), findsOneWidget);
  });

  testWidgets('payout method detail actions call saved method APIs', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: PayoutsBinding(), home: const PayoutMethodsScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('payout_method_method_boa')),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey<String>('payout_method_method_boa')));
    await tester.pumpAndSettle();

    expect(find.byType(PayoutMethodDetailScreen), findsOneWidget);
    final Finder detailScroll = find.byType(Scrollable).first;

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('payout_method_set_default_button')),
      120,
      scrollable: detailScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('payout_method_set_default_button')));
    await tester.pumpAndSettle();
    expect(
      apiClient.patchRequests,
      contains(
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method_boa/default', <String, dynamic>{}),
      ),
    );

    await tester.enterText(
      find.byKey(const ValueKey<String>('payout_method_account_holder_field')),
      'QA Provider',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('payout_method_bank_name_field')),
      'Updated Bank',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey<String>('payout_method_save_metadata_button')));
    final PrimaryButton saveMetadataButton = tester.widget<PrimaryButton>(
      find.byKey(const ValueKey<String>('payout_method_save_metadata_button')),
    );
    expect(saveMetadataButton.isLoading, isFalse);
    expect(saveMetadataButton.onPressed, isNotNull);
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey<String>('payout_method_save_metadata_button')),
        matching: find.byType(ElevatedButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      apiClient.patchRequests,
      contains(
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method_boa', <String, dynamic>{
          'accountHolderName': 'QA Provider',
          'bankName': 'Updated Bank',
        }),
      ),
    );

    await tester.ensureVisible(find.byKey(const ValueKey<String>('payout_method_verify_button')));
    await tester.tap(find.byKey(const ValueKey<String>('payout_method_verify_button')));
    await tester.pumpAndSettle();
    expect(
      apiClient.postRequests,
      contains(
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method_boa/verify', <String, dynamic>{
          'verificationMethod': 'MANUAL',
        }),
      ),
    );

    await tester.ensureVisible(find.byKey(const ValueKey<String>('payout_method_deactivate_button')));
    await tester.tap(find.byKey(const ValueKey<String>('payout_method_deactivate_button')));
    await tester.pumpAndSettle();
    expect(
      apiClient.patchRequests,
      contains(
        const _BodyRequest('${Endpoints.providerPayoutMethods}/method_boa', <String, dynamic>{
          'isActive': false,
        }),
      ),
    );

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('payout_method_delete_button')),
      120,
      scrollable: detailScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('payout_method_delete_button')));
    await tester.pumpAndSettle();
    expect(apiClient.deleteRequests, contains('${Endpoints.providerPayoutMethods}/method_boa'));
  });

  testWidgets('add payout method form submits bank account API request', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: PayoutsBinding(), home: const AddPayoutMethodScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('add_payout_method_screen')), findsOneWidget);
    expect(apiClient.postRequests, isEmpty);

    final DropdownButtonFormField<PayoutBankAccountType> accountTypeDropdown = tester
        .widget<DropdownButtonFormField<PayoutBankAccountType>>(
          find.byKey(const ValueKey<String>('payout_account_type_dropdown')),
        );
    final OutlineInputBorder enabledBorder =
        accountTypeDropdown.decoration.enabledBorder! as OutlineInputBorder;
    expect(enabledBorder.borderSide.style, BorderStyle.solid);
    expect(enabledBorder.borderSide.width, greaterThan(0));

    await tester.enterText(find.byType(TextFormField).at(0), 'Sylvia Bond');
    await tester.enterText(find.byType(TextFormField).at(1), 'Chase Bank');
    await tester.enterText(find.byType(TextFormField).at(2), '110000000');
    await tester.enterText(find.byType(TextFormField).at(3), '000123456789');
    await tester.enterText(find.byType(TextFormField).at(4), 'US');
    await tester.enterText(find.byType(TextFormField).at(5), 'USD');
    await tester.scrollUntilVisible(
      find.text('link_bank_account'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('link_bank_account'));
    await tester.pumpAndSettle();

    expect(apiClient.postRequests, <_BodyRequest>[
      const _BodyRequest(Endpoints.providerPayoutBankAccounts, <String, dynamic>{
        'accountHolderName': 'Sylvia Bond',
        'bankName': 'Chase Bank',
        'accountType': 'CHECKING',
        'country': 'US',
        'currency': 'USD',
        'routingNumber': '110000000',
        'accountNumber': '000123456789',
      }),
    ]);
  });

  testWidgets('request payout screen uses practical form controls and result route', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: PayoutsBinding(), home: const RequestPayoutScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('request_payout_screen')), findsOneWidget);
    expect(find.text('request_payout'), findsWidgets);
    expect(find.text('withdrawal_amount'), findsOneWidget);
    expect(find.text('available_balance'), findsOneWidget);
    expect(find.byType(CustomTextField), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '1205');
    await tester.scrollUntilVisible(
      find.byType(PrimaryButton),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('payout_result_screen')), findsOneWidget);
    expect(find.text('payout_requested'), findsOneWidget);

    await tester.ensureVisible(find.text('view_payout_history'));
    await tester.tap(find.text('view_payout_history'));
    await tester.pumpAndSettle();
    expect(find.byType(PayoutHistoryScreen), findsOneWidget);
  });

  testWidgets('request payout screen renders backend preview after amount changes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(initialBinding: PayoutsBinding(), home: const RequestPayoutScreen());
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '1205');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(
      apiClient.getRequests,
      contains(
        const _GetRequest(Endpoints.providerPayoutsPreview, <String, String>{
          'amount': '1205',
          'payoutMethodId': 'method_chase',
        }),
      ),
    );
    expect(find.text(r'$1,205.00'), findsWidgets);
    expect(find.text(r'$5.00'), findsOneWidget);
    expect(find.text(r'$1,200.00'), findsOneWidget);
  });

  testWidgets('settings payout rows push payout routes', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return GetMaterialApp(
            initialBinding: BindingsBuilder(() {
              if (!Get.isRegistered<ApiClient>()) {
                Get.lazyPut<ApiClient>(() => _PayoutsTestApiClient());
              }
              if (!Get.isRegistered<ProfileController>()) {
                Get.lazyPut<ProfileController>(
                  () => ProfileController(profileService: const _FakeProfileService()),
                );
              }
              SettingsBinding().dependencies();
              PayoutsBinding().dependencies();
            }),
            home: const SettingsScreen(),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final Finder settingsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_earnings')),
      320,
      scrollable: settingsScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_earnings')));
    await tester.pumpAndSettle();
    expect(find.byType(EarningsScreen), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.arrow_left_2).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_payout_methods')),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_payout_methods')));
    await tester.pumpAndSettle();
    expect(find.byType(PayoutMethodsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeProfileService implements ProfileService {
  const _FakeProfileService();

  @override
  Future<ProfileModel> getProfile() async => ProfileModel.empty();

  @override
  Future<ProfileModel?> updateProfile({required ProfileRequestModel request}) async => ProfileModel.empty();
}

class _NoopAuthService implements AuthService {
  const _NoopAuthService();

  @override
  SessionModel? get currentSession => null;

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async => false;

  @override
  Future<bool> deleteAccount() async => false;

  @override
  Future<void> clearSession() async {}

  @override
  Future<bool> deleteSession(String id) async => false;

  @override
  Future<bool> forgotPassword({required String email}) async => false;

  @override
  Future<List<SessionActivityModel>> getSessions() async => const <SessionActivityModel>[];

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async => null;

  @override
  Future<LoginResultModel> login({required String email, required String password}) async =>
      const LoginResultModel();

  @override
  Future<bool> logout() async => false;

  @override
  Future<bool> logoutAllSessions() async => false;

  @override
  Future<UserModel?> me() async => null;

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async {}

  @override
  Future<SessionModel?> refreshSession() async => null;

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async => null;

  @override
  Future<bool> resendOtp({required String email}) async => false;

  @override
  Future<bool> resendVerificationEmail({required String email}) async => false;

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async => false;

  @override
  Future<void> setRememberMe(bool value) async {}

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async => false;

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async => false;
}

class _PayoutsTestApiClient implements ApiClient {
  final List<_GetRequest> getRequests = <_GetRequest>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];
  final List<String> deleteRequests = <String>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<http.Response>> delete(String url, {Map<String, String>? headers}) async {
    deleteRequests.add(url);
    return Success<http.Response>(http.Response('{"success":true,"data":{"id":"method_boa"}}', 200));
  }

  @override
  Future<ApiResult<http.Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(_GetRequest(uri, queryParams));
    if (uri == Endpoints.providerPayoutsPreview) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"amount":1205,"processingFee":5,"totalToReceive":1200,"currency":"USD"}}',
          200,
        ),
      );
    }
    if (uri == '${Endpoints.providerPayoutMethods}/method_boa') {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"id":"method_boa","type":"BANK_ACCOUNT","bankName":"Bank of America","maskedAccount":"Checking Account **** 1234","accountHolderName":"Sylvia Bond","verificationStatus":"PENDING","isDefault":false,"isActive":true}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerPayoutsSummary) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"currency":"USD","totalPaidOut":1240.50,"giftCredits":350,"netEarnings":12450.80,"pendingPayouts":1205,"availableForPayout":1205}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerPayouts) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":[{"id":"payout_1","reference":"txn_001234","amount":2450,"currency":"USD","status":"COMPLETED","createdAt":"2023-10-18T00:00:00.000Z"},{"id":"payout_2","reference":"txn_001235","amount":850,"currency":"USD","status":"PENDING","createdAt":"2023-10-21T00:00:00.000Z"},{"id":"payout_3","reference":"txn_001236","amount":1200,"currency":"USD","status":"FAILED","createdAt":"2023-10-14T00:00:00.000Z"},{"id":"payout_4","reference":"txn_001237","amount":120,"currency":"USD","status":"COMPLETED","createdAt":"2026-03-01T00:00:00.000Z"},{"id":"payout_5","reference":"txn_001238","amount":650,"currency":"USD","status":"PENDING","createdAt":"2023-10-22T00:00:00.000Z"}]}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerPayoutMethods) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"methods":[{"id":"method_chase","type":"BANK_ACCOUNT","bankName":"chase_bank_personal","maskedAccount":"Checking Account **** 4291","accountHolderName":"Sylvia Bond","verificationStatus":"VERIFIED","isDefault":true,"isActive":true},{"id":"method_boa","type":"BANK_ACCOUNT","bankName":"bank_of_america","maskedAccount":"Checking Account **** 1234","accountHolderName":"Sylvia Bond","verificationStatus":"PENDING","isDefault":false,"isActive":true},{"id":"method_wells","type":"BANK_ACCOUNT","bankName":"wells_fargo","maskedAccount":"Checking Account **** 8888","accountHolderName":"Sylvia Bond","verificationStatus":"PENDING","isDefault":false,"isActive":true}]}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerEarningsSummary) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"currency":"USD","totalEarnings":12450.80,"pendingPayouts":1205,"availableForPayout":1205,"paidOut":1240.50}}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerEarningsChart) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":[{"label":"mon","amount":120},{"label":"tue","amount":320},{"label":"wed","amount":220},{"label":"thu","amount":280},{"label":"fri","amount":410},{"label":"sat","amount":360},{"label":"sun","amount":500}]}',
          200,
        ),
      );
    }
    if (uri == Endpoints.providerEarningsLedger) {
      return Success<http.Response>(http.Response('{"success":true,"data":[]}', 200));
    }
    return const Failure<http.Response>('offline');
  }

  @override
  Future<ApiResult<http.Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    return Success<http.Response>(
      http.Response(
        '{"success":true,"data":{"id":"method_boa","type":"BANK_ACCOUNT","bankName":"Bank of America","maskedAccount":"Checking Account **** 1234","accountHolderName":"Sylvia Bond","verificationStatus":"VERIFIED","isDefault":true,"isActive":true}}',
        200,
      ),
    );
  }

  @override
  Future<ApiResult<http.Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_BodyRequest(url, body));
    if (url == Endpoints.providerPayoutsRequest) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"id":"payout_test","reference":"PO-TEST","amount":1205,"currency":"USD","status":"PENDING","createdAt":"2026-06-24T09:30:00.000Z"}}',
          200,
        ),
      );
    }
    if (url == Endpoints.providerPayoutBankAccounts) {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"id":"method_created","type":"BANK_ACCOUNT","bankName":"Chase Bank","maskedAccount":"Checking Account **** 6789","accountHolderName":"Sylvia Bond","verificationStatus":"VERIFIED","isDefault":false,"isActive":true}}',
          200,
        ),
      );
    }
    if (url == '${Endpoints.providerPayoutMethods}/method_boa/verify') {
      return Success<http.Response>(
        http.Response(
          '{"success":true,"data":{"id":"method_boa","type":"BANK_ACCOUNT","bankName":"Bank of America","maskedAccount":"Checking Account **** 1234","accountHolderName":"Sylvia Bond","verificationStatus":"VERIFIED","isDefault":false,"isActive":true}}',
          200,
        ),
      );
    }
    return const Failure<http.Response>('offline');
  }

  @override
  Future<ApiResult<http.Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  void updateHeader(String token, String languageCode) {}
}

class _GetRequest {
  final String uri;
  final Map<String, String>? queryParams;

  const _GetRequest(this.uri, this.queryParams);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is _GetRequest &&
            runtimeType == other.runtimeType &&
            uri == other.uri &&
            _stringMapEquals(queryParams, other.queryParams);
  }

  @override
  int get hashCode => Object.hash(uri, queryParams);

  @override
  String toString() => '_GetRequest(uri: $uri, queryParams: $queryParams)';
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is _BodyRequest &&
            runtimeType == other.runtimeType &&
            uri == other.uri &&
            _mapEquals(body, other.body);
  }

  @override
  int get hashCode => Object.hash(uri, Object.hashAll(body.entries));

  @override
  String toString() => '_BodyRequest(uri: $uri, body: $body)';
}

bool _stringMapEquals(Map<String, String>? left, Map<String, String>? right) {
  if (identical(left, right)) return true;
  if (left == null || right == null || left.length != right.length) return false;
  for (final MapEntry<String, String> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}

bool _mapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}
