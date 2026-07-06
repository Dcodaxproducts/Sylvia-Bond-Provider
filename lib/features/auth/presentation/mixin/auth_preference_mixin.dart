import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

mixin AuthPreferenceMixin on GetxController {
  AuthService get authService;

  bool _rememberMe = false;
  bool get rememberMe => _rememberMe;

  String _rememberedEmail = '';
  String get rememberedEmail => _rememberedEmail;

  String _rememberedPassword = '';
  String get rememberedPassword => _rememberedPassword;

  Future<void> toggleRememberMe(bool? value) async {
    _rememberMe = value ?? false;
    if (!_rememberMe) {
      _rememberedEmail = '';
      _rememberedPassword = '';
    }
    await authService.setRememberMe(_rememberMe);
    update();
  }

  void loadRememberedCredentials() {
    _rememberMe = authService.rememberMe;
    if (!_rememberMe) return;

    _rememberedEmail = authService.rememberedEmail;
    _rememberedPassword = authService.rememberedPassword;
  }

  Future<void> persistRememberedCredentials(String email, String password) async {
    await authService.persistRememberedCredentials(email: email, password: password);
  }
}
