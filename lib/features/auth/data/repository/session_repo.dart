import '../model/models.dart';

abstract class SessionRepo {
  String? get refreshToken;

  bool get rememberMe;

  String get rememberedEmail;

  String get rememberedPassword;

  Future<void> saveSession(SessionModel session);

  Future<void> clearSession();

  Future<void> setRememberMe(bool value);

  Future<void> saveRememberedCredentials({required String email, required String password});
}
