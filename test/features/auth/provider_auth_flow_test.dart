import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/controller/auth_controller.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/forget_screen.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/login.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/view/register.dart';
import 'package:sylvia_bond_provider/features/categories/data/model/models.dart';
import 'package:sylvia_bond_provider/features/categories/domain/service/category_service.dart';
import 'package:sylvia_bond_provider/features/categories/presentation/controller/category_controller.dart';
import 'package:sylvia_bond_provider/features/dashboard/domain/binding/dashboard_binding.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/domain/service/home_service.dart';
import 'package:sylvia_bond_provider/features/home/presentation/controller/home_controller.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('provider sign in renders reference content', (WidgetTester tester) async {
    await _pumpAuthScreen(tester, const LoginScreen());

    expect(find.text('welcome_back'), findsOneWidget);
    expect(find.text('provider_sign_in_subtitle'), findsOneWidget);
    expect(find.text('email'), findsOneWidget);
    expect(find.text('password'), findsOneWidget);
    expect(find.text('remember_me'), findsOneWidget);
    expect(find.text('forgot_password?'), findsOneWidget);
    expect(find.text('provider_social_divider'), findsOneWidget);
  });

  testWidgets('provider sign in submits credentials and opens dashboard', (WidgetTester tester) async {
    final _RecordingAuthService authService = _RecordingAuthService(
      loginResult: const LoginResultModel(session: SessionModel(accessToken: 'token')),
    );
    await _pumpAuthScreen(tester, const LoginScreen(), authService: authService);

    await _enterTextField(tester, 0, 'provider@example.com');
    await _enterTextField(tester, 1, 'password123');
    await _tapText(tester, 'sign_in');

    expect(authService.loginEmails, <String>['provider@example.com']);
    expect(authService.loginPasswords, <String>['password123']);
    expect(find.text('dashboard_greeting'), findsOneWidget);
  });

  testWidgets('unverified login opens account verification flow', (WidgetTester tester) async {
    final _RecordingAuthService authService = _RecordingAuthService(
      loginResult: const LoginResultModel(emailNotVerified: true),
    );
    await _pumpAuthScreen(tester, const LoginScreen(), authService: authService);

    await _enterTextField(tester, 0, 'provider@example.com');
    await _enterTextField(tester, 1, 'password123');
    await _tapText(tester, 'sign_in');

    expect(authService.resentVerificationEmails, <String>['provider@example.com']);
    expect(find.text('confirm_your_email'), findsOneWidget);

    await _enterEditableText(tester, 0, '123456');
    await _tapText(tester, 'verify');

    expect(authService.verifiedEmailEmails, <String>['provider@example.com']);
    expect(authService.verifiedEmailOtps, <String>['123456']);
    expect(find.text('account_created'), findsOneWidget);
  });

  testWidgets('account verification failure keeps otp screen recoverable', (WidgetTester tester) async {
    final _RecordingAuthService authService = _RecordingAuthService(
      loginResult: const LoginResultModel(emailNotVerified: true),
      verifyEmailResult: false,
    );
    await _pumpAuthScreen(tester, const LoginScreen(), authService: authService);

    await _enterTextField(tester, 0, 'provider@example.com');
    await _enterTextField(tester, 1, 'password123');
    await _tapText(tester, 'sign_in');
    expect(find.text('confirm_your_email'), findsOneWidget);

    await _enterEditableText(tester, 0, '123456');
    await _tapText(tester, 'verify');

    expect(authService.verifiedEmailEmails, <String>['provider@example.com']);
    expect(authService.verifiedEmailOtps, <String>['123456']);
    expect(find.text('confirm_your_email'), findsOneWidget);
    expect(find.text('account_created'), findsNothing);
    expect(AuthController.find.isLoading, isFalse);

    authService.verifyEmailResult = true;
    await _tapText(tester, 'verify');

    expect(authService.verifiedEmailOtps, <String>['123456', '123456']);
    expect(find.text('account_created'), findsOneWidget);
  });

  testWidgets('forgot password follows otp reset success flow', (WidgetTester tester) async {
    final _RecordingAuthService authService = await _pumpAuthScreen(tester, const ForgetScreen());

    expect(find.text('forgot_password'), findsOneWidget);

    await _enterTextField(tester, 0, 'provider@example.com');
    await _tapText(tester, 'verify');
    expect(authService.forgotPasswordEmails, <String>['provider@example.com']);
    expect(find.text('otp_verification'), findsOneWidget);

    await _enterEditableText(tester, 0, '123456');
    await _tapText(tester, 'verify');
    expect(authService.verifiedResetOtpEmails, <String>['provider@example.com']);
    expect(authService.verifiedResetOtps, <String>['123456']);
    expect(find.text('create_new_password'), findsOneWidget);

    await _enterTextField(tester, 0, 'password123');
    await _enterTextField(tester, 1, 'password123');
    await _tapText(tester, 'reset_password');
    expect(authService.resetPasswordRequests, hasLength(1));
    expect(authService.resetPasswordRequests.single.email, 'provider@example.com');
    expect(authService.resetPasswordRequests.single.otp, '123456');
    expect(authService.resetPasswordRequests.single.newPassword, 'password123');
    expect(find.text('password_changed'), findsOneWidget);
  });

  testWidgets('forgot password shows compact leading back button', (WidgetTester tester) async {
    await _pumpAuthScreen(tester, const ForgetScreen());

    final Finder backButton = find.byKey(const ValueKey<String>('auth_back_button'));
    expect(backButton, findsOneWidget);
    expect(tester.getSize(backButton).width, closeTo(36.sp, 0.1));
    expect(tester.getTopLeft(backButton).dx, lessThanOrEqualTo(18.sp));
  });

  testWidgets('provider sign up follows three step wizard', (WidgetTester tester) async {
    final _RecordingAuthService authService = await _pumpAuthScreen(tester, const RegisterScreen());

    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('signup_fixed_header')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('signup_progress')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('signup_step_scroll')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey<String>('signup_progress')),
        matching: find.byKey(const ValueKey<String>('signup_step_scroll')),
      ),
      findsNothing,
    );
    expect(find.text('provider_signup_account_info'), findsOneWidget);
    expect(find.text('create_provider_account'), findsOneWidget);
    expect(find.text('first_name'), findsOneWidget);
    expect(find.text('last_name'), findsOneWidget);
    expect(find.text('provider_user_name'), findsNothing);
    expect(find.text('contact_number'), findsOneWidget);

    await _enterTextField(tester, 0, 'Shafique');
    await _enterTextField(tester, 1, 'Khan');
    await _enterTextField(tester, 2, 'provider@example.com');
    await _enterTextField(tester, 3, '+15551234567');
    await _enterTextField(tester, 4, 'password123');
    await _tapText(tester, 'continue_to_step_2');
    expect(find.byKey(const ValueKey<String>('signup_progress')), findsOneWidget);
    expect(find.text('business_information'), findsOneWidget);
    expect(find.text('business_details'), findsOneWidget);
    expect(find.text('business_category'), findsOneWidget);
    expect(find.text('Gift Supplier'), findsOneWidget);
    expect(find.text('why_invite_friends'), findsOneWidget);

    await _enterTextField(tester, 0, 'Global Logistics Solutions');
    await _enterTextField(tester, 1, 'TAX-123');
    await _enterTextField(tester, 2, '21 Market Street');
    await _tapText(tester, 'continue');
    expect(find.byKey(const ValueKey<String>('signup_progress')), findsOneWidget);
    expect(find.text('fulfillment_setup'), findsOneWidget);
    expect(find.text('how_will_you_fulfill_orders'), findsOneWidget);
    expect(find.text('pickup_only'), findsOneWidget);
    expect(find.text('delivery_only'), findsOneWidget);
    expect(find.text('automatic_order_acceptance'), findsNothing);

    await _tapText(tester, 'both_methods');
    await _tapText(tester, 'create_account');
    expect(authService.registerRequests, hasLength(1));
    expect(authService.registerRequests.single.firstName, 'Shafique');
    expect(authService.registerRequests.single.lastName, 'Khan');
    expect(authService.registerRequests.single.email, 'provider@example.com');
    expect(authService.registerRequests.single.businessName, 'Global Logistics Solutions');
    expect(authService.registerRequests.single.businessCategoryId, 'category-1');
    expect(authService.registerRequests.single.businessAddress, '21 Market Street');
    expect(authService.registerRequests.single.fulfillmentMethods, <String>['PICKUP', 'DELIVERY']);
    expect(find.text('dashboard_greeting'), findsOneWidget);
    expect(find.text('operational_summary'), findsOneWidget);
  });

  testWidgets('provider sign up failure keeps final step recoverable', (WidgetTester tester) async {
    final _RecordingAuthService authService = _RecordingAuthService(registerSession: null);
    await _pumpAuthScreen(tester, const RegisterScreen(), authService: authService);

    await _enterTextField(tester, 0, 'Shafique');
    await _enterTextField(tester, 1, 'Khan');
    await _enterTextField(tester, 2, 'provider@example.com');
    await _enterTextField(tester, 3, '+15551234567');
    await _enterTextField(tester, 4, 'password123');
    await _tapText(tester, 'continue_to_step_2');
    await _enterTextField(tester, 0, 'Global Logistics Solutions');
    await _enterTextField(tester, 1, 'TAX-123');
    await _enterTextField(tester, 2, '21 Market Street');
    await _tapText(tester, 'continue');
    await _tapText(tester, 'create_account');

    expect(authService.registerRequests, hasLength(1));
    expect(find.text('fulfillment_setup'), findsOneWidget);
    expect(find.text('dashboard_greeting'), findsNothing);
    expect(AuthController.find.isLoading, isFalse);

    authService.registerSession = const SessionModel(accessToken: 'token');
    await _tapText(tester, 'create_account');

    expect(authService.registerRequests, hasLength(2));
    expect(find.text('dashboard_greeting'), findsOneWidget);
  });

  testWidgets('provider sign up back button returns to previous step', (WidgetTester tester) async {
    await _pumpAuthScreen(tester, const RegisterScreen());

    await _enterTextField(tester, 0, 'Shafique');
    await _enterTextField(tester, 1, 'Khan');
    await _enterTextField(tester, 2, 'provider@example.com');
    await _enterTextField(tester, 3, '+15551234567');
    await _enterTextField(tester, 4, 'password123');
    await _tapText(tester, 'continue_to_step_2');
    expect(find.text('business_details'), findsOneWidget);

    await _tapBackButton(tester);
    expect(find.text('create_provider_account'), findsOneWidget);
    expect(find.text('business_details'), findsNothing);

    await _tapText(tester, 'continue_to_step_2');
    await _enterTextField(tester, 0, 'Global Logistics Solutions');
    await _enterTextField(tester, 2, '21 Market Street');
    await _tapText(tester, 'continue');
    expect(find.text('fulfillment_setup'), findsOneWidget);

    await _tapBackButton(tester);
    expect(find.text('business_details'), findsOneWidget);
    expect(find.text('fulfillment_setup'), findsNothing);
  });
}

Future<void> _tapBackButton(WidgetTester tester) async {
  final Finder finder = find.byKey(const ValueKey<String>('auth_back_button'));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final Finder finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enterTextField(WidgetTester tester, int index, String text) async {
  final Finder finder = find.byType(TextFormField).at(index);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  await tester.pump();
}

Future<void> _enterEditableText(WidgetTester tester, int index, String text) async {
  final Finder finder = find.byType(EditableText).at(index);
  await tester.ensureVisible(finder);
  await tester.enterText(finder, text);
  await tester.pump();
}

Future<_RecordingAuthService> _pumpAuthScreen(
  WidgetTester tester,
  Widget child, {
  _RecordingAuthService? authService,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final _RecordingAuthService resolvedAuthService = authService ?? _RecordingAuthService();
  Get.lazyPut<AuthController>(() => AuthController(authService: resolvedAuthService));
  Get.lazyPut<CategoryController>(() => CategoryController(categoryService: const _FakeCategoryService()));
  DashboardBinding().dependencies();
  Get.lazyPut<HomeController>(() => HomeController(homeService: const _FakeHomeService()));

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (BuildContext context, Widget? _) => GetMaterialApp(home: child),
    ),
  );
  await tester.pump();
  return resolvedAuthService;
}

class _FakeHomeService implements HomeService {
  const _FakeHomeService();

  @override
  Future<HomeDashboardModel> getDashboard() async => HomeDashboardModel.empty();
}

class _FakeCategoryService implements CategoryService {
  const _FakeCategoryService();

  @override
  Future<List<BusinessCategoryModel>> getBusinessCategories({
    BusinessCategoryQueryModel query = const BusinessCategoryQueryModel(limit: 20, isActive: true),
  }) async {
    return const <BusinessCategoryModel>[BusinessCategoryModel(id: 'category-1', name: 'Gift Supplier')];
  }
}

class _RecordingAuthService implements AuthService {
  final LoginResultModel loginResult;
  SessionModel? registerSession;
  bool verifyEmailResult;
  final List<String> forgotPasswordEmails = <String>[];
  final List<String> loginEmails = <String>[];
  final List<String> loginPasswords = <String>[];
  final List<String> verifiedResetOtpEmails = <String>[];
  final List<String> verifiedResetOtps = <String>[];
  final List<String> verifiedEmailEmails = <String>[];
  final List<String> verifiedEmailOtps = <String>[];
  final List<String> resentVerificationEmails = <String>[];
  final List<ResetPasswordRequestModel> resetPasswordRequests = <ResetPasswordRequestModel>[];
  final List<RegisterRequestModel> registerRequests = <RegisterRequestModel>[];

  _RecordingAuthService({
    this.loginResult = const LoginResultModel(),
    this.registerSession = const SessionModel(accessToken: 'token'),
    this.verifyEmailResult = true,
  });

  @override
  SessionModel? get currentSession => null;

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async => true;

  @override
  Future<bool> deleteAccount() async => true;

  @override
  Future<void> clearSession() async {}

  @override
  Future<bool> deleteSession(String id) async => true;

  @override
  Future<bool> forgotPassword({required String email}) async {
    forgotPasswordEmails.add(email);
    return true;
  }

  @override
  Future<List<SessionActivityModel>> getSessions() async => const <SessionActivityModel>[];

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async => null;

  @override
  Future<LoginResultModel> login({required String email, required String password}) async {
    loginEmails.add(email);
    loginPasswords.add(password);
    return loginResult;
  }

  @override
  Future<bool> logout() async => true;

  @override
  Future<bool> logoutAllSessions() async => true;

  @override
  Future<UserModel?> me() async => null;

  @override
  Future<SessionModel?> refreshSession() async => null;

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async {
    registerRequests.add(request);
    return registerSession;
  }

  @override
  Future<bool> resendOtp({required String email}) async => true;

  @override
  Future<bool> resendVerificationEmail({required String email}) async {
    resentVerificationEmails.add(email);
    return true;
  }

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async {
    resetPasswordRequests.add(request);
    return true;
  }

  @override
  Future<void> setRememberMe(bool value) async {}

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async {}

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async {
    verifiedEmailEmails.add(email);
    verifiedEmailOtps.add(otp);
    return verifyEmailResult;
  }

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async {
    verifiedResetOtpEmails.add(email);
    verifiedResetOtps.add(otp);
    return true;
  }
}
