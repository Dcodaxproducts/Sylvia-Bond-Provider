import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin AuthPasswordMixin on GetxController {
  AuthService get authService;

  bool get isLoading;
  set isLoading(bool value);

  String _resetEmail = '';
  String get resetEmail => _resetEmail;

  String _resetOtp = '';
  String get resetOtp => _resetOtp;

  Future<bool> forgotPassword(String email) async {
    final String trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      AppToast.error('validation_email');
      return false;
    }

    isLoading = true;
    final bool sent = await authService.forgotPassword(email: trimmedEmail);
    isLoading = false;
    if (!sent) return false;

    _resetEmail = trimmedEmail;
    _resetOtp = '';
    return true;
  }

  Future<bool> resendPasswordResetOtp({String? email}) async {
    final String targetEmail = (email?.trim().isNotEmpty ?? false) ? email!.trim() : _resetEmail;
    if (targetEmail.isEmpty) {
      AppToast.error('validation_email');
      return false;
    }

    isLoading = true;
    final bool resent = await authService.resendOtp(email: targetEmail);
    isLoading = false;
    if (!resent) return false;

    _resetEmail = targetEmail;
    AppToast.success('verification_code_resent');
    return true;
  }

  Future<bool> verifyResetOtp({required String email, required String otp}) async {
    final String trimmedEmail = email.trim();
    final String trimmedOtp = otp.trim();
    if (trimmedOtp.length != 6) {
      AppToast.error('validation_otp_length');
      return false;
    }

    isLoading = true;
    final bool verified = await authService.verifyResetOtp(email: trimmedEmail, otp: trimmedOtp);
    isLoading = false;
    if (!verified) return false;

    _resetEmail = trimmedEmail;
    _resetOtp = trimmedOtp;
    return true;
  }

  Future<bool> resetPassword(ResetPasswordRequestModel request) async {
    isLoading = true;
    final bool reset = await authService.resetPassword(request);
    isLoading = false;
    if (!reset) return false;

    _resetEmail = '';
    _resetOtp = '';
    return true;
  }

  Future<bool> changePassword({required String currentPassword, required String newPassword}) async {
    isLoading = true;
    final bool changed = await authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    isLoading = false;
    return changed;
  }
}
