import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'ratings_repo.dart';

class RatingsRepoImpl implements RatingsRepo {
  final ApiClient apiClient;

  const RatingsRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getSummary() async => await apiClient.get(Endpoints.providerReviewsSummary);

  @override
  Future<ApiResult<Response>> getFilterOptions() async =>
      await apiClient.get(Endpoints.providerReviewsFilterOptions);

  @override
  Future<ApiResult<Response>> getReviews(Map<String, String> queryParams) async =>
      await apiClient.get(Endpoints.providerReviews, queryParams: queryParams);

  @override
  Future<ApiResult<Response>> getReview(String id) async =>
      await apiClient.get('${Endpoints.providerReviews}/$id');

  @override
  Future<ApiResult<Response>> createResponse(String id, Map<String, dynamic> body) async =>
      await apiClient.post('${Endpoints.providerReviews}/$id/response', body);

  @override
  Future<ApiResult<Response>> updateResponse(String id, Map<String, dynamic> body) async =>
      await apiClient.patch('${Endpoints.providerReviews}/$id/response', body);

  @override
  Future<ApiResult<Response>> deleteResponse(String id) async =>
      await apiClient.delete('${Endpoints.providerReviews}/$id/response');
}
