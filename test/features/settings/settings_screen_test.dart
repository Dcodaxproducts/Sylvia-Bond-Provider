import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:iconsax/iconsax.dart';
import 'package:toastification/toastification.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/widgets/primary_button.dart';
import 'package:sylvia_bond_provider/core/widgets/primary_switch.dart';
import 'package:sylvia_bond_provider/core/widgets/textfield.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/business_info/domain/binding/business_info_binding.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/view/business_info_screen.dart';
import 'package:sylvia_bond_provider/features/dashboard/data/model/dashboard_models.dart';
import 'package:sylvia_bond_provider/features/dashboard/domain/binding/dashboard_binding.dart';
import 'package:sylvia_bond_provider/features/dashboard/presentation/view/dashboard_screen.dart';
import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/view/documents_screen.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';
import 'package:sylvia_bond_provider/features/notifications/domain/binding/notifications_binding.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/view/notification_preferences_screen.dart';
import 'package:sylvia_bond_provider/features/profile/data/model/models.dart';
import 'package:sylvia_bond_provider/features/profile/domain/binding/profile_binding.dart';
import 'package:sylvia_bond_provider/features/profile/domain/service/profile_service.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/controller/profile_controller.dart';
import 'package:sylvia_bond_provider/features/profile/presentation/view/edit_profile_screen.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/binding/ratings_binding.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/view/customer_reviews_screen.dart';
import 'package:sylvia_bond_provider/features/chat/domain/binding/chat_binding.dart';
import 'package:sylvia_bond_provider/features/settings/domain/binding/settings_binding.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/controller/settings_controller.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/change_password_screen.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/privacy_policy_screen.dart';
import 'package:sylvia_bond_provider/features/settings/presentation/view/settings_screen.dart';
import 'package:sylvia_bond_provider/features/support/domain/binding/support_binding.dart';
import 'package:sylvia_bond_provider/features/support/presentation/view/contact_support_screen.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';

void main() {
  final TestWidgetsFlutterBinding binding = TestWidgetsFlutterBinding.ensureInitialized();
  late _RecordingAuthService authService;
  late _RecordingDocumentsService documentsService;

  setUp(() {
    binding.window.physicalSizeTestValue = const Size(375, 812);
    binding.window.devicePixelRatioTestValue = 1.0;
    Get.reset();
    Get.testMode = true;
    authService = _RecordingAuthService();
    documentsService = _RecordingDocumentsService();
    Get.lazyPut<ApiClient>(() => _FailingApiClient());
    Get.put<AuthController>(AuthController(authService: authService));
    Get.put<ProfileController>(ProfileController(profileService: const _FakeProfileService()));
    Get.put<UploadsController>(UploadsController(uploadsService: const _FakeUploadsService()));
    Get.put<DocumentsController>(DocumentsController(documentsService: documentsService));
    BusinessInfoBinding().dependencies();
    NotificationsBinding().dependencies();
    SettingsBinding().dependencies();
    ChatBinding().dependencies();
    SupportBinding().dependencies();
  });

  tearDown(() {
    binding.window.clearPhysicalSizeTestValue();
    binding.window.clearDevicePixelRatioTestValue();
    Get.testMode = false;
    Get.reset();
  });

  test('settings feature keeps the full architecture layer scaffold', () {
    final List<String> expectedFiles = <String>[
      'lib/features/settings/data/model/models.dart',
      'lib/features/settings/data/repository/settings_repo.dart',
      'lib/features/settings/data/repository/settings_repo_impl.dart',
      'lib/features/settings/domain/service/settings_service.dart',
      'lib/features/settings/domain/service/settings_service_impl.dart',
      'lib/features/settings/domain/binding/settings_binding.dart',
      'lib/features/settings/presentation/controller/settings_controller.dart',
      'lib/features/settings/presentation/view/settings_screen.dart',
      'lib/features/settings/presentation/view/change_password_screen.dart',
      'lib/features/settings/presentation/view/privacy_policy_screen.dart',
      'lib/features/support/presentation/view/contact_support_screen.dart',
      'lib/features/support/presentation/view/help_center_screen.dart',
      'lib/features/profile/presentation/controller/profile_controller.dart',
      'lib/features/business_info/presentation/view/business_info_screen.dart',
      'lib/features/notifications/presentation/view/notification_preferences_screen.dart',
      'lib/features/documents/presentation/view/documents_screen.dart',
    ];

    for (final String path in expectedFiles) {
      expect(File(path).existsSync(), isTrue, reason: '$path should exist');
    }

    final String bindingSource = File(
      'lib/features/settings/domain/binding/settings_binding.dart',
    ).readAsStringSync();
    final String controllerSource = File(
      'lib/features/settings/presentation/controller/settings_controller.dart',
    ).readAsStringSync();

    expect(bindingSource, contains('Get.lazyPut<SettingsRepo>'));
    expect(bindingSource, contains('Get.lazyPut<SettingsService>'));
    expect(bindingSource, contains('SettingsController(settingsService: Get.find())'));
    expect(controllerSource, contains('final SettingsService settingsService'));
    expect(controllerSource, isNot(contains('TextEditingController')));
    expect(controllerSource, isNot(contains('GlobalKey<FormState>')));
    expect(controllerSource, isNot(contains('updateProfile')));
    expect(controllerSource, isNot(contains('saveNotificationPreferences')));
  });

  test('settings controller exposes hub sections only', () {
    final SettingsController controller = SettingsController.find;

    expect(controller.sections.length, 6);
    expect(controller.privacySections.length, 4);
    final List<String> supportIds = controller.sections
        .firstWhere((section) => section.titleKey == 'support')
        .items
        .map((item) => item.id)
        .toList(growable: false);
    expect(supportIds, containsAllInOrder(<String>['ratings', 'chat']));
    expect(supportIds, isNot(contains('ratings_chat')));
    final List<String> accountIds = controller.sections
        .firstWhere((section) => section.titleKey == 'account')
        .items
        .map((item) => item.id)
        .toList(growable: false);
    expect(accountIds, containsAllInOrder(<String>['profile', 'business_information', 'documents']));
  });

  testWidgets('documents stay lazy until the settings row opens the feature', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(initialBinding: SettingsBinding(), home: const SettingsScreen()),
          );
        },
      ),
    );
    await tester.pump();

    expect(documentsService.definitionsLoadCount, 0);
    expect(documentsService.myDocumentsLoadCount, 0);

    final Finder documentsItem = find.byKey(const ValueKey<String>('settings_item_documents'));
    await tester.scrollUntilVisible(documentsItem, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(documentsItem);
    await tester.pumpAndSettle();

    expect(find.byType(DocumentsScreen), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('provider_documents_screen')), findsOneWidget);
    expect(documentsService.definitionsLoadCount, 1);
    expect(documentsService.myDocumentsLoadCount, 1);
  });

  testWidgets('settings screen matches profile hub structure and pushes main routes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(initialBinding: SettingsBinding(), home: const SettingsScreen()),
          );
        },
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('settings_screen')), findsOneWidget);
    expect(find.text('profile'), findsWidgets);
    expect(find.text('Live Provider'), findsOneWidget);
    expect(find.text('provider@example.com'), findsOneWidget);
    expect(find.text('Member since Jan 2026'), findsOneWidget);
    final double appBarBottom = tester.getRect(find.byType(AppBar).first).bottom;
    final double memberSinceBottom = tester.getRect(find.text('Member since Jan 2026')).bottom;
    expect(
      memberSinceBottom <= appBarBottom - 8,
      isTrue,
      reason:
          'Member since text should have breathing room inside the Settings tab header. '
          'memberSinceBottom=$memberSinceBottom appBarBottom=$appBarBottom',
    );
    expect(find.text('account'), findsOneWidget);
    expect(find.text('business_information'), findsOneWidget);
    final Container accountSection = tester.widget<Container>(
      find.byKey(const ValueKey<String>('settings_section_account')),
    );
    final BoxDecoration accountDecoration = accountSection.decoration! as BoxDecoration;
    expect(accountDecoration.borderRadius, AppRadius.r16);

    await tester.tap(find.byKey(const ValueKey<String>('settings_item_profile')));
    await tester.pumpAndSettle();
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.text('edit_profile'), findsOneWidget);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    final Finder emailItem = find.byKey(const ValueKey<String>('settings_item_email'));
    await tester.scrollUntilVisible(emailItem, 400, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(emailItem);
    await tester.pumpAndSettle();
    await tester.tap(emailItem);
    await tester.pumpAndSettle();
    expect(find.byType(NotificationPreferencesScreen), findsOneWidget);
    expect(find.text('user_setting'), findsOneWidget);
    expect(find.byType(PrimarySwitch), findsWidgets);
    expect(find.byType(PrimaryButton), findsOneWidget);
  });

  testWidgets('ratings and chat settings rows are separate destinations', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(
              initialBinding: BindingsBuilder(() {
                if (Get.isRegistered<ApiClient>()) {
                  Get.delete<ApiClient>(force: true);
                }
                Get.put<ApiClient>(_FailingApiClient(), permanent: true);
                SettingsBinding().dependencies();
                RatingsBinding().dependencies();
                ChatBinding().dependencies();
              }),
              home: const SettingsScreen(),
            ),
          );
        },
      ),
    );
    await tester.pump();

    final Finder settingsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_ratings')),
      400,
      scrollable: settingsScroll,
    );
    expect(find.text('provider_ratings'), findsOneWidget);
    expect(find.text('provider_chat'), findsOneWidget);
    expect(find.text('provider_ratings_chat'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('settings_item_ratings')));
    await tester.pumpAndSettle();
    expect(find.byType(CustomerReviewsScreen), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.arrow_left_2).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_chat')),
      400,
      scrollable: settingsScroll,
    );
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_chat')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('chat_threads_screen')), findsOneWidget);
    expect(find.text('customer_chat'), findsOneWidget);
  });

  testWidgets('business, password, contact, and privacy routes render practical controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(initialBinding: SettingsBinding(), home: const SettingsScreen()),
          );
        },
      ),
    );
    await tester.pump();

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_business_information')));
    await tester.pumpAndSettle();
    expect(find.byType(BusinessInfoScreen), findsOneWidget);
    expect(find.text('business_info'), findsOneWidget);
    expect(find.byType(CustomTextField), findsWidgets);
    expect(find.text('save_changes'), findsOneWidget);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    final Finder passwordItem = find.byKey(const ValueKey<String>('settings_item_password'));
    await tester.scrollUntilVisible(passwordItem, 400, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(passwordItem);
    await tester.pumpAndSettle();
    await tester.tap(passwordItem);
    await tester.pumpAndSettle();
    expect(find.byType(ChangePasswordScreen), findsOneWidget);
    expect(find.text('change_password'), findsWidgets);
    expect(find.byType(CustomTextField), findsNWidgets(3));
    expect(find.text('active_sessions'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'oldpassword');
    await tester.enterText(find.byType(TextFormField).at(1), 'newpassword');
    await tester.enterText(find.byType(TextFormField).at(2), 'newpassword');
    await tester.ensureVisible(find.text('reset_password'));
    await tester.tap(find.text('reset_password'));
    await tester.pumpAndSettle();
    expect(authService.changedPasswordPairs, <String>['oldpassword:newpassword']);

    await tester.tap(find.byType(BackButton).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_contact_us')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey<String>('settings_item_contact_us')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_contact_us')));
    await tester.pumpAndSettle();
    expect(find.byType(ContactSupportScreen), findsOneWidget);
    expect(find.text('contact_support'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('send_message'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(CustomTextField), findsWidgets);
    expect(find.text('send_message'), findsOneWidget);

    await tester.tap(find.byIcon(Iconsax.arrow_left_2).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('settings_item_privacy_policy')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey<String>('settings_item_privacy_policy')));
    await tester.pumpAndSettle();
    expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
    expect(find.text('privacy_policy'), findsOneWidget);
    expect(find.text('accept_continue'), findsOneWidget);
  });

  testWidgets('dashboard settings tab renders the settings feature', (WidgetTester tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(
              initialBinding: BindingsBuilder(() {
                DashboardBinding().dependencies();
                _registerFakeHome();
                ProfileBinding().dependencies();
                BusinessInfoBinding().dependencies();
                NotificationsBinding().dependencies();
                SettingsBinding().dependencies();
              }),
              home: const DashboardScreen(),
            ),
          );
        },
      ),
    );
    await tester.pump();

    final Finder dashboardNav = find.byKey(const ValueKey<String>('dashboard_bottom_nav'));
    await tester.tap(
      find.descendant(of: dashboardNav, matching: find.byIcon(DashboardData.navItems[4].icon)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('settings_screen')), findsOneWidget);
    expect(find.text('profile'), findsWidgets);
    expect(find.text('dashboard_business_name'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('direct settings screen does not initialize lazy home controller for header', (
    WidgetTester tester,
  ) async {
    _registerFakeHome();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(initialBinding: SettingsBinding(), home: const SettingsScreen()),
          );
        },
      ),
    );
    await tester.pump();

    expect(find.text('Live Provider'), findsOneWidget);
    expect(find.text('dashboard_business_name'), findsNothing);
    expect(Get.isPrepared<HomeController>(), isTrue);
  });

  testWidgets('logout calls auth service and returns to login', (WidgetTester tester) async {
    binding.window.physicalSizeTestValue = const Size(800, 600);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (BuildContext context, Widget? child) {
          return ToastificationWrapper(
            child: GetMaterialApp(initialBinding: SettingsBinding(), home: const SettingsScreen()),
          );
        },
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(find.text('logout'), 400, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('logout'));
    await tester.pumpAndSettle();

    expect(authService.logoutCount, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}

void _registerFakeHome() {
  Get.lazyPut<HomeController>(() => HomeController(homeService: const _FakeHomeService()));
}

class _FakeHomeService implements HomeService {
  const _FakeHomeService();

  @override
  Future<HomeDashboardModel> getDashboard() async => HomeDashboardModel.empty().copyWith(
    provider: const HomeProviderModel(businessName: 'dashboard_business_name'),
  );
}

class _FailingApiClient implements ApiClient {
  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<http.Response>> delete(String url, {Map<String, String>? headers}) async =>
      const Failure<http.Response>('offline');

  @override
  Future<ApiResult<http.Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async => const Failure<http.Response>('offline');

  @override
  Future<ApiResult<http.Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  Future<ApiResult<http.Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  Future<ApiResult<http.Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => const Failure<http.Response>('offline');

  @override
  void updateHeader(String token, String languageCode) {}
}

class _FakeProfileService implements ProfileService {
  const _FakeProfileService();

  @override
  Future<ProfileModel> getProfile() async => ProfileModel.empty().copyWith(
    nameKey: 'Live Provider',
    handle: 'provider@example.com',
    memberSinceKey: 'Member since Jan 2026',
    email: 'provider@example.com',
    firstName: 'Live',
    lastName: 'Provider',
  );

  @override
  Future<ProfileModel?> updateProfile({required ProfileRequestModel request}) async {
    return ProfileModel.empty().copyWith(
      firstName: request.firstName,
      lastName: request.lastName,
      phone: request.phone,
      avatarUrl: request.avatarUrl,
    );
  }
}

class _FakeUploadsService implements UploadsService {
  const _FakeUploadsService();

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async =>
      const UploadResultModel(id: 'upload-1', publicUrl: 'https://cdn.example.com/avatar.png');
}

class _RecordingDocumentsService implements DocumentsService {
  int definitionsLoadCount = 0;
  int myDocumentsLoadCount = 0;

  @override
  Future<List<DocumentModel>> getDocumentDefinitions() async {
    definitionsLoadCount++;
    return const <DocumentModel>[];
  }

  @override
  Future<List<DocumentModel>> getMyDocuments() async {
    myDocumentsLoadCount++;
    return const <DocumentModel>[];
  }

  @override
  Future<DocumentSubmissionModel?> submitDocument(SubmitDocumentRequestModel request) async => null;

  @override
  Future<DocumentSubmissionModel?> updateDocument({required String id, required String fileUrl}) async =>
      null;
}

class _RecordingAuthService implements AuthService {
  final List<String> changedPasswordPairs = <String>[];
  int logoutCount = 0;

  @override
  SessionModel? get currentSession => null;

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async {
    changedPasswordPairs.add('$currentPassword:$newPassword');
    return true;
  }

  @override
  Future<bool> deleteAccount() async => true;

  @override
  Future<void> clearSession() async {}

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
  Future<bool> logout() async {
    logoutCount++;
    return true;
  }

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
