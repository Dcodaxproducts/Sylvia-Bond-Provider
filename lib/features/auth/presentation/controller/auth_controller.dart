import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/mixin/auth_password_mixin.dart';
import 'package:sylvia_bond_provider/features/auth/presentation/mixin/auth_preference_mixin.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AuthController extends GetxController
    with AuthPreferenceMixin, AuthPasswordMixin
    implements GetxService {
  @override
  final AuthService authService;

  AuthController({required this.authService}) {
    loadRememberedCredentials();
  }

  static AuthController get find => Get.find<AuthController>();

  bool _isLoading = false;

  @override
  bool get isLoading => _isLoading;

  bool _loginNeedsEmailVerification = false;
  bool get loginNeedsEmailVerification => _loginNeedsEmailVerification;

  SessionModel? _session;
  SessionModel? get session => _session;

  List<SessionActivityModel> _activeSessions = const <SessionActivityModel>[];
  List<SessionActivityModel> get activeSessions => _activeSessions;

  String _verificationEmail = '';
  String get verificationEmail => _verificationEmail;

  @override
  set isLoading(bool value) {
    _isLoading = value;
    update();
  }

  Future<bool> login({required String email, required String password}) async {
    final String trimmedEmail = email.trim();
    isLoading = true;
    final LoginResultModel result = await authService.login(email: trimmedEmail, password: password);
    _session = result.session;
    _loginNeedsEmailVerification = false;
    if (result.emailNotVerified) {
      _verificationEmail = trimmedEmail;
      _loginNeedsEmailVerification = await authService.resendVerificationEmail(email: trimmedEmail);
    }
    isLoading = false;
    final bool loggedIn = _session != null;
    if (loggedIn) await persistRememberedCredentials(trimmedEmail, password);
    return loggedIn;
  }

  Future<bool> register(RegisterRequestModel request) async {
    _verificationEmail = request.email;

    isLoading = true;
    _session = await authService.register(request);
    isLoading = false;
    return _session != null;
  }

  Future<bool> startGuestSession() async {
    isLoading = true;
    _session = await authService.guestSession();
    isLoading = false;
    return _session != null;
  }

  Future<bool> logout() async {
    isLoading = true;
    final bool loggedOut = await authService.logout();
    if (loggedOut) _session = null;
    isLoading = false;
    return loggedOut;
  }

  Future<void> clearSession() async {
    isLoading = true;
    await authService.clearSession();
    _session = null;
    isLoading = false;
  }

  Future<void> loadSessions() async {
    isLoading = true;
    _activeSessions = await authService.getSessions();
    isLoading = false;
  }

  Future<bool> logoutAllSessions() async {
    isLoading = true;
    final bool loggedOut = await authService.logoutAllSessions();
    if (loggedOut) {
      _session = null;
      _activeSessions = const <SessionActivityModel>[];
    }
    isLoading = false;
    return loggedOut;
  }

  Future<bool> deleteSession(String id) async {
    isLoading = true;
    final bool deleted = await authService.deleteSession(id);
    if (deleted) {
      _activeSessions = _activeSessions.where((SessionActivityModel session) => session.id != id).toList();
    }
    isLoading = false;
    return deleted;
  }

  Future<bool> verifyEmail(String otp) async {
    final String trimmedOtp = otp.trim();
    final String email = _verificationEmail.trim();
    if (trimmedOtp.length != 6) {
      AppToast.error('validation_otp_length');
      return false;
    }
    if (email.isEmpty) {
      AppToast.error('validation_email');
      return false;
    }

    isLoading = true;
    final bool verified = await authService.verifyEmail(email: email, otp: trimmedOtp);
    isLoading = false;
    return verified;
  }

  Future<bool> resendOtp() async {
    final String email = _verificationEmail.trim();
    if (email.isEmpty) {
      AppToast.error('validation_email');
      return false;
    }

    isLoading = true;
    final bool resent = await authService.resendVerificationEmail(email: email);
    isLoading = false;
    if (resent) AppToast.success('verification_code_resent');
    return resent;
  }

  Future<bool> deleteAccount() async {
    isLoading = true;
    final bool deleted = await authService.deleteAccount();
    isLoading = false;
    if (deleted) AppToast.success('account_deleted');
    return deleted;
  }

  void setVerificationEmail(String email) => _verificationEmail = email.trim();
}
