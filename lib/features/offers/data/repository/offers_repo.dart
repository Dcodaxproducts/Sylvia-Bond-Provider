import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/imports.dart';

abstract class OffersRepo {
  Future<ApiResult<Response>> getOffers(Map<String, String> queryParams);

  Future<ApiResult<Response>> getOffer(String id);

  Future<ApiResult<Response>> createOffer(Map<String, dynamic> body);

  Future<ApiResult<Response>> updateOffer(String id, Map<String, dynamic> body);

  Future<ApiResult<Response>> deleteOffer(String id);
}
