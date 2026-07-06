import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

import 'offers_repo.dart';

class OffersRepoImpl implements OffersRepo {
  final ApiClient apiClient;

  const OffersRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getOffers(Map<String, String> queryParams) async {
    return await apiClient.get(Endpoints.providerOffers, queryParams: queryParams);
  }

  @override
  Future<ApiResult<Response>> getOffer(String id) async =>
      await apiClient.get('${Endpoints.providerOffers}/$id');

  @override
  Future<ApiResult<Response>> createOffer(Map<String, dynamic> body) async {
    return await apiClient.post(Endpoints.providerOffers, body);
  }

  @override
  Future<ApiResult<Response>> updateOffer(String id, Map<String, dynamic> body) async {
    return await apiClient.patch('${Endpoints.providerOffers}/$id', body);
  }

  @override
  Future<ApiResult<Response>> deleteOffer(String id) async {
    return await apiClient.delete('${Endpoints.providerOffers}/$id');
  }
}
