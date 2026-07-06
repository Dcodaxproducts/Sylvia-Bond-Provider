import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class RatingsRepo {
  Future<ApiResult<Response>> getSummary();

  Future<ApiResult<Response>> getFilterOptions();

  Future<ApiResult<Response>> getReviews(Map<String, String> queryParams);

  Future<ApiResult<Response>> getReview(String id);

  Future<ApiResult<Response>> createResponse(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> updateResponse(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> deleteResponse(String id);
}
