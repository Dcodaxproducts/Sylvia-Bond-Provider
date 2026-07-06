import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'refunds_repo.dart';

class RefundsRepoImpl implements RefundsRepo {
  final ApiClient apiClient;

  const RefundsRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getRefundRequests(Map<String, String> queryParams) async {
    return apiClient.get(Endpoints.providerRefundRequests, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getSummary() async {
    return apiClient.get(Endpoints.providerRefundRequestsSummary);
  }

  @override
  Future<ApiResult<Response>> getRejectReasons() async {
    return apiClient.get(Endpoints.providerRefundRequestsRejectReasons);
  }

  @override
  Future<ApiResult<Response>> getRefundRequest(String id) async {
    return apiClient.get('${Endpoints.providerRefundRequests}/$id');
  }

  @override
  Future<ApiResult<Response>> runRefundAction(String id, Map<String, dynamic> body) async {
    return apiClient.post('${Endpoints.providerRefundRequests}/$id/action', body);
  }
}
