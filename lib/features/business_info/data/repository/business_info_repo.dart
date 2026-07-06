import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class BusinessInfoRepo {
  Future<ApiResult<Response>> getBusinessInfo();

  Future<ApiResult<Response>> updateBusinessInfo(Map<String, dynamic> body);
}
