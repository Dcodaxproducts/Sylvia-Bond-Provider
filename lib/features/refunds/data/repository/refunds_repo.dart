import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class RefundsRepo {
  Future<ApiResult<Response>> getRefundRequests(Map<String, String> queryParams);

  Future<ApiResult<Response>> getSummary();

  Future<ApiResult<Response>> getRejectReasons();

  Future<ApiResult<Response>> getRefundRequest(String id);

  Future<ApiResult<Response>> runRefundAction(String id, Map<String, dynamic> body);
}
