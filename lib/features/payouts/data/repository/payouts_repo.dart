import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class PayoutsRepo {
  Future<ApiResult<Response>> getSummary();

  Future<ApiResult<Response>> getEarningsSummary(Map<String, String> queryParams);

  Future<ApiResult<Response>> getEarningsChart(Map<String, String> queryParams);

  Future<ApiResult<Response>> getEarningsLedger(Map<String, String> queryParams);

  Future<ApiResult<Response>> getPayouts(Map<String, String> queryParams);

  Future<ApiResult<Response>> previewPayout(Map<String, String> queryParams);

  Future<ApiResult<Response>> requestPayout(Map<String, dynamic> body);

  Future<ApiResult<Response>> getPayout(String id);

  Future<ApiResult<Response>> runPayoutAction(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> getPayoutMethods();

  Future<ApiResult<Response>> createBankAccount(Map<String, dynamic> body);

  Future<ApiResult<Response>> getPayoutMethod(String id);

  Future<ApiResult<Response>> updatePayoutMethod(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> deletePayoutMethod(String id);

  Future<ApiResult<Response>> setDefaultPayoutMethod(String id);

  Future<ApiResult<Response>> verifyPayoutMethod(String id, Map<String, dynamic> body);
}
