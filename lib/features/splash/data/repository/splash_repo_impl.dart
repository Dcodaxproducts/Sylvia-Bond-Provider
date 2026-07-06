import '../../../../core/api/api_client.dart';
import '../../../../core/api/api_result.dart';
import '../../../../imports.dart';
import 'splash_repo.dart';

class SplashRepoImpl implements SplashRepo {
  final ApiClient apiClient;
  final SharedPreferences prefs;
  SplashRepoImpl({required this.prefs, required this.apiClient});

  @override
  Future<ApiResult<Response>> getConfig() async => await apiClient.get(Endpoints.config);

  @override
  Future<bool> saveFirstTime() async => await prefs.setBool(SharedKeys.onBoardingSkip, false);

  @override
  bool getFirstTime() => prefs.getBool(SharedKeys.onBoardingSkip) ?? true;

  @override
  bool hasStoredAccessToken() {
    final String token = prefs.getString(SharedKeys.token) ?? '';
    return token.isNotEmpty;
  }

  @override
  bool hasStoredRefreshToken() {
    final String refreshToken = prefs.getString(SharedKeys.refreshToken) ?? '';
    return refreshToken.isNotEmpty;
  }
}
