import 'package:get/get.dart';
import 'package:sylvia_bond_provider/features/auth/data/model/models.dart';
import 'package:sylvia_bond_provider/features/auth/domain/service/auth_service.dart';
import '../../data/model/config_model.dart';
import '../../domain/service/splash_service.dart';

class SplashController extends GetxController implements GetxService {
  final SplashService splashService;
  final AuthService authService;

  SplashController({required this.splashService, required this.authService});

  static SplashController get find => Get.find<SplashController>();

  ConfigModel? _settingModel;
  ConfigModel? get settingModel => _settingModel;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  set isLoading(bool value) {
    _isLoading = value;
    update();
  }

  Future<void> getConfig() async {
    isLoading = true;
    // Service returns ConfigModel? — null means failure (toast already shown)
    _settingModel = await splashService.getConfig();
    isLoading = false;
  }

  Future<void> saveFirstTime() async => await splashService.saveFirstTime();
  bool get isFirstTime => splashService.getFirstTime();

  Future<bool> restoreAuthSession() async {
    if (splashService.hasStoredAccessToken()) {
      final UserModel? user = await authService.me();
      if (_isProviderUser(user)) {
        return true;
      }

      if (splashService.hasStoredRefreshToken()) {
        final SessionModel? refreshedSession = await authService.refreshSession();
        if (refreshedSession != null && refreshedSession.isProvider) {
          return true;
        }
      }

      await authService.clearSession();
      return false;
    }

    if (!splashService.hasStoredRefreshToken()) return false;
    final SessionModel? refreshedSession = await authService.refreshSession();
    if (refreshedSession != null && refreshedSession.isProvider) {
      return true;
    }

    await authService.clearSession();
    return false;
  }

  bool _isProviderUser(UserModel? user) {
    final String role = (user?.role ?? '').toUpperCase();
    return role == 'PROVIDER';
  }
}
