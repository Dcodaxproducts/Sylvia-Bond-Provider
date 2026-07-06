import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'uploads_repo.dart';

class UploadsRepoImpl implements UploadsRepo {
  final ApiClient apiClient;
  final Client rawClient;

  UploadsRepoImpl({required this.apiClient, Client? rawClient}) : rawClient = rawClient ?? Client();

  @override
  Future<ApiResult<Response>> createPresignedUpload(Map<String, dynamic> body) async {
    return await apiClient.post(Endpoints.uploadsPresignedUrl, body);
  }

  @override
  Future<ApiResult<Response>> uploadBytes({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  }) async {
    try {
      final Response response = await rawClient.put(
        Uri.parse(uploadUrl),
        headers: <String, String>{'Content-Type': contentType},
        body: bytes,
      );
      if (response.statusCode >= 200 && response.statusCode < 300) return Success<Response>(response);
      return Failure<Response>('upload_failed', statusCode: response.statusCode);
    } catch (_) {
      return const Failure<Response>('upload_failed');
    }
  }

  @override
  Future<ApiResult<Response>> completeUpload(Map<String, dynamic> body) async {
    return await apiClient.post(Endpoints.uploadsComplete, body);
  }
}
