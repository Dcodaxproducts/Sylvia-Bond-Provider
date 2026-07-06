import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'profile_repo.dart';

class ProfileRepoImpl implements ProfileRepo {
  final ApiClient apiClient;

  const ProfileRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getProfile() async => await apiClient.get(Endpoints.authMe);

  @override
  Future<ApiResult<Response>> updateProfile(Map<String, dynamic> body) async =>
      await apiClient.patch(Endpoints.authMe, body);
}
