import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class UploadsRepo {
  Future<ApiResult<Response>> createPresignedUpload(Map<String, dynamic> body);

  Future<ApiResult<Response>> uploadBytes({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  });

  Future<ApiResult<Response>> completeUpload(Map<String, dynamic> body);
}
