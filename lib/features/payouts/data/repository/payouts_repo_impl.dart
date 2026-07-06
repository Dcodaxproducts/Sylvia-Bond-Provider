import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'payouts_repo.dart';

class PayoutsRepoImpl implements PayoutsRepo {
  final ApiClient apiClient;

  const PayoutsRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getSummary() async => await apiClient.get(Endpoints.providerPayoutsSummary);

  @override
  Future<ApiResult<Response>> getEarningsSummary(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerEarningsSummary, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> getEarningsChart(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerEarningsChart, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> getEarningsLedger(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerEarningsLedger, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> getPayouts(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerPayouts, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> previewPayout(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerPayoutsPreview, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> requestPayout(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.providerPayoutsRequest, body);

  @override
  Future<ApiResult<Response>> getPayout(String id) async =>
      await apiClient.get('${Endpoints.providerPayouts}/$id');

  @override
  Future<ApiResult<Response>> runPayoutAction(String id, Map<String, dynamic> body) async =>
      await apiClient.post('${Endpoints.providerPayouts}/$id/action', body);

  @override
  Future<ApiResult<Response>> getPayoutMethods() async =>
      await apiClient.get(Endpoints.providerPayoutMethods);

  @override
  Future<ApiResult<Response>> createBankAccount(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.providerPayoutBankAccounts, body);

  @override
  Future<ApiResult<Response>> getPayoutMethod(String id) async =>
      await apiClient.get('${Endpoints.providerPayoutMethods}/$id');

  @override
  Future<ApiResult<Response>> updatePayoutMethod(String id, Map<String, dynamic> body) async =>
      await apiClient.patch('${Endpoints.providerPayoutMethods}/$id', body);

  @override
  Future<ApiResult<Response>> deletePayoutMethod(String id) async =>
      await apiClient.delete('${Endpoints.providerPayoutMethods}/$id');

  @override
  Future<ApiResult<Response>> setDefaultPayoutMethod(String id) async =>
      await apiClient.patch('${Endpoints.providerPayoutMethods}/$id/default', <String, dynamic>{});

  @override
  Future<ApiResult<Response>> verifyPayoutMethod(String id, Map<String, dynamic> body) async =>
      await apiClient.post('${Endpoints.providerPayoutMethods}/$id/verify', body);
}
