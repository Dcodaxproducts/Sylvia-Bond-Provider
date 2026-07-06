import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class ProfileRepo {
  Future<ApiResult<Response>> getProfile();

  Future<ApiResult<Response>> updateProfile(Map<String, dynamic> body);
}
