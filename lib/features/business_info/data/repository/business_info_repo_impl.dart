import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'business_info_repo.dart';

class BusinessInfoRepoImpl implements BusinessInfoRepo {
  final ApiClient apiClient;

  const BusinessInfoRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getBusinessInfo() async => await apiClient.get(Endpoints.providerBusinessInfo);

  @override
  Future<ApiResult<Response>> updateBusinessInfo(Map<String, dynamic> body) async =>
      await apiClient.patch(Endpoints.providerBusinessInfo, body);
}
