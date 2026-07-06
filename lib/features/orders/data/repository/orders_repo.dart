import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class OrdersRepo {
  Future<ApiResult<Response>> getOrders(Map<String, String> queryParams);

  Future<ApiResult<Response>> getSummary(Map<String, String> queryParams);

  Future<ApiResult<Response>> getRejectReasons();

  Future<ApiResult<Response>> getOrderDetails(String id);

  Future<ApiResult<Response>> runOrderAction(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> getTimeline(String id);

  Future<ApiResult<Response>> getChecklist(String id);

  Future<ApiResult<Response>> updateChecklist(String id, Map<String, dynamic> body);
}
