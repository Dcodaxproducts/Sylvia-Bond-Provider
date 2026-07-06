import 'dart:convert';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';
import '../../data/model/models.dart';
import '../../data/repository/auth_repo.dart';
import '../../data/repository/session_repo.dart';
import 'auth_service.dart';

class AuthServiceImpl implements AuthService {
  final AuthRepo authRepo;
  final SessionRepo sessionRepo;

  SessionModel? _currentSession;

  AuthServiceImpl({required this.authRepo, required this.sessionRepo});

  @override
  SessionModel? get currentSession => _currentSession;

  @override
  bool get rememberMe => sessionRepo.rememberMe;

  @override
  String get rememberedEmail => sessionRepo.rememberedEmail;

  @override
  String get rememberedPassword => sessionRepo.rememberedPassword;

  @override
  Future<LoginResultModel> login({required String email, required String password}) async {
    final ApiResult<Response> result = await authRepo.login(<String, dynamic>{
      'email': email,
      'password': password,
    });
    if (result case Failure<Response>()) {
      return LoginResultModel(emailNotVerified: _isEmailNotVerifiedFailure(result));
    }

    return LoginResultModel(session: await _sessionFromResult(result));
  }

  @override
  Future<SessionModel?> register(RegisterRequestModel request) async {
    final ApiResult<Response> result = await authRepo.register(request.toJson());
    return await _sessionFromResult(result);
  }

  @override
  Future<SessionModel?> guestSession({List<String> capabilities = const <String>[]}) async {
    final ApiResult<Response> result = await authRepo.guestSession(<String, dynamic>{
      'capabilities': capabilities,
    });
    return await _sessionFromResult(result, persist: false);
  }

  @override
  Future<SessionModel?> refreshSession() async {
    final String? refreshToken = sessionRepo.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) return null;

    final ApiResult<Response> result = await authRepo.refresh(<String, dynamic>{
      'refreshToken': refreshToken,
    });
    return await _sessionFromResult(result);
  }

  @override
  Future<bool> logout() async {
    final ApiResult<Response> result = await authRepo.logout();
    if (result case Success<Response>()) {
      await clearSession();
      return true;
    }
    return false;
  }

  @override
  Future<List<SessionActivityModel>> getSessions() async {
    final ApiResult<Response> result = await authRepo.sessions();
    if (result case Success(data: final Response response)) {
      return _listFromResponse(response.body)
          .map((Map<String, dynamic> item) => SessionActivityModel.fromJson(item))
          .where((SessionActivityModel item) => item.id.isNotEmpty)
          .toList();
    }
    return const <SessionActivityModel>[];
  }

  @override
  Future<bool> logoutAllSessions() async {
    final ApiResult<Response> result = await authRepo.logoutAllSessions();
    if (result case Success<Response>()) {
      await clearSession();
      return true;
    }
    return false;
  }

  @override
  Future<bool> deleteSession(String id) async {
    if (id.trim().isEmpty) return false;

    final ApiResult<Response> result = await authRepo.deleteSession(id);
    return result is Success<Response>;
  }

  @override
  Future<UserModel?> me() async {
    final ApiResult<Response> result = await authRepo.me();
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final dynamic data = json?['data'];
      if (data is Map<String, dynamic>) return UserModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<bool> forgotPassword({required String email}) async {
    final ApiResult<Response> result = await authRepo.forgotPassword(<String, dynamic>{'email': email});
    return result is Success<Response>;
  }

  @override
  Future<bool> resendOtp({required String email}) async {
    final ApiResult<Response> result = await authRepo.resendOtp(<String, dynamic>{'email': email});
    return result is Success<Response>;
  }

  @override
  Future<bool> resendVerificationEmail({required String email}) async {
    final ApiResult<Response> result = await authRepo.resendVerificationEmail(<String, dynamic>{
      'email': email,
    });
    return result is Success<Response>;
  }

  @override
  Future<bool> verifyResetOtp({required String email, required String otp}) async {
    final ApiResult<Response> result = await authRepo.verifyResetOtp(<String, dynamic>{
      'email': email,
      'otp': otp,
    });
    return result is Success<Response>;
  }

  @override
  Future<bool> resetPassword(ResetPasswordRequestModel request) async {
    final ApiResult<Response> result = await authRepo.resetPassword(request.toJson());
    return result is Success<Response>;
  }

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async {
    final ApiResult<Response> result = await authRepo.verifyResetOtp(<String, dynamic>{
      'email': email,
      'otp': otp,
    });
    return result is Success<Response>;
  }

  @override
  Future<bool> changePassword({required String currentPassword, required String newPassword}) async {
    final ApiResult<Response> result = await authRepo.changePassword(<String, dynamic>{
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
    return result is Success<Response>;
  }

  @override
  Future<bool> deleteAccount() async {
    final ApiResult<Response> result = await authRepo.deleteAccount();
    if (result case Success<Response>()) {
      await clearSession();
      return true;
    }
    return false;
  }

  @override
  Future<void> setRememberMe(bool value) async => await sessionRepo.setRememberMe(value);

  @override
  Future<void> persistRememberedCredentials({required String email, required String password}) async =>
      await sessionRepo.saveRememberedCredentials(email: email, password: password);

  Future<SessionModel?> _sessionFromResult(ApiResult<Response> result, {bool persist = true}) async {
    if (result case Success(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      if (json == null) return null;

      final SessionModel? session = SessionResponseModel.fromJson(json).data;
      if (session != null && persist && !session.isProvider) {
        await clearSession();
        return null;
      }
      _currentSession = session;
      if (session != null && persist) await sessionRepo.saveSession(session);
      return session;
    }
    return null;
  }

  @override
  Future<void> clearSession() async {
    _currentSession = null;
    await sessionRepo.clearSession();
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> _listFromResponse(String body) {
    final Map<String, dynamic>? json = _decodeResponse(body);
    final dynamic data = json?['data'];
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().toList();
    }
    if (data is Map) {
      final dynamic items = data['items'] ?? data['sessions'] ?? data['results'];
      if (items is List) {
        return items.whereType<Map<String, dynamic>>().toList();
      }
    }
    return const <Map<String, dynamic>>[];
  }

  bool _isEmailNotVerifiedFailure(Failure<Response> failure) {
    if (failure.errorCode == 'EMAIL_NOT_VERIFIED') return true;
    return failure.statusCode == 403 && failure.userVerified == false;
  }
}
