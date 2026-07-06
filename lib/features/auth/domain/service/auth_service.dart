import '../../data/model/models.dart';

abstract class AuthService {
  SessionModel? get currentSession;

  bool get rememberMe;

  String get rememberedEmail;

  String get rememberedPassword;

  Future<LoginResultModel> login({required String email, required String password});

  Future<SessionModel?> register(RegisterRequestModel request);

  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]});

  Future<SessionModel?> refreshSession();

  Future<bool> logout();

  Future<List<SessionActivityModel>> getSessions();

  Future<bool> logoutAllSessions();

  Future<bool> deleteSession(String id);

  Future<UserModel?> me();

  Future<bool> forgotPassword({required String email});

  Future<bool> resendOtp({required String email});

  Future<bool> resendVerificationEmail({required String email});

  Future<bool> verifyResetOtp({required String email, required String otp});

  Future<bool> resetPassword(ResetPasswordRequestModel request);

  Future<bool> verifyEmail({required String email, required String otp});

  Future<bool> changePassword({required String currentPassword, required String newPassword});

  Future<bool> deleteAccount();

  Future<void> clearSession();

  Future<void> setRememberMe(bool value);

  Future<void> persistRememberedCredentials({required String email, required String password});
}
