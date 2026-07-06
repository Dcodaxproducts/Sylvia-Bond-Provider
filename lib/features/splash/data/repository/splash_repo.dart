import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:http/http.dart';

abstract class SplashRepo {
  Future<ApiResult<Response>> getConfig();
  Future<bool> saveFirstTime();
  bool getFirstTime();
  bool hasStoredAccessToken();
  bool hasStoredRefreshToken();
}
