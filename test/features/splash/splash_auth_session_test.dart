import 'package:flutter_test/flutter_test.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/splash/data/model/config_model.dart';
import 'package:sylvia_bond_provider/features/splash/domain/service/splash_service.dart';
import 'package:sylvia_bond_provider/features/splash/presentation/controller/splash_controller.dart';

void main() {
  group('splash auth session restore', () {
    test('validates stored access token through auth me API before restoring', () async {
      const _FakeSplashService splashService = _FakeSplashService(hasAccessToken: true);
      final _FakeAuthService authService = _FakeAuthService(
        meUser: const UserModel(id: 'provider-1', role: 'PROVIDER'),
      );
      final SplashController controller = SplashController(
        splashService: splashService,
        authService: authService,
      );

      final bool restored = await controller.restoreAuthSession();

      expect(restored, isTrue);
      expect(authService.meCount, 1);
      expect(authService.refreshCount, 0);
      expect(authService.clearCount, 0);
    });

    test('clears session when stored access token fails verification', () async {
      const _FakeSplashService splashService = _FakeSplashService(hasAccessToken: true);
      final _FakeAuthService authService = _FakeAuthService();
      final SplashController controller = SplashController(
        splashService: splashService,
        authService: authService,
      );

      final bool restored = await controller.restoreAuthSession();

      expect(restored, isFalse);
      expect(authService.meCount, 1);
      expect(authService.clearCount, 1);
    });

    test('uses refresh token when no access token is stored', () async {
      const _FakeSplashService splashService = _FakeSplashService(hasRefreshToken: true);
      final _FakeAuthService authService = _FakeAuthService(
        refreshResult: const SessionModel(
          accessToken: 'new-token',
          user: UserModel(role: 'PROVIDER'),
        ),
      );
      final SplashController controller = SplashController(
        splashService: splashService,
        authService: authService,
      );

      final bool restored = await controller.restoreAuthSession();

      expect(restored, isTrue);
      expect(authService.meCount, 0);
      expect(authService.refreshCount, 1);
      expect(authService.clearCount, 0);
    });
  });
}

class _FakeSplashService implements SplashService {
  final bool hasAccessToken;
  final bool hasRefreshToken;

  const _FakeSplashService({this.hasAccessToken = false, this.hasRefreshToken = false});

  @override
  Future<ConfigModel?> getConfig() async => null;

  @override
  bool getFirstTime() => false;

  @override
  bool hasStoredAccessToken() => hasAccessToken;

  @override
  bool hasStoredRefreshToken() => hasRefreshToken;

  @override
  Future<bool> saveFirstTime() async => true;
}

class _FakeAuthService implements AuthService {
  final UserModel? meUser;
  final SessionModel? refreshResult;
  int meCount = 0;
  int refreshCount = 0;
  int clearCount = 0;

  _FakeAuthService({this.meUser, this.refreshResult});

  @override
  SessionModel? get currentSession => null;

  @override
  bool get rememberMe => false;

  @override
  String get rememberedEmail => '';

  @override
  String get rememberedPassword => '';

  @override
  Future<LoginResultModel> login({required String email, required String password}) async =>
      const LoginResultModel();

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async => null;

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async => null;

  @override
  Future<SessionModel?> refreshSession() async {
    refreshCount++;
    return refreshResult;
  }

  @override
  Future<bool> logout() async => false;

  @override
  Future<List<SessionActivityModel>> getSessions() async => const <SessionActivityModel>[];

  @override
  Future<bool> logoutAllSessions() async => false;

  @override
  Future<bool> deleteSession(String id) async => false;

  @override
  Future<UserModel?> me() async {
    meCount++;
    return meUser;
  }

  @override
  Future<bool> forgotPassword({required String email}) async => false;

  @override
  Future<bool> resendOtp({required String email}) async => false;

  @override
  Future<bool> resendVerificationEmail({required String email}) async => false;

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async => false;

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async => false;

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async => false;

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async => false;

  @override
  Future<bool> deleteAccount() async => false;

  @override
  Future<void> clearSession() async {
    clearCount++;
  }

  @override
  Future<void> setRememberMe(bool value) async {}

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async {}
}
