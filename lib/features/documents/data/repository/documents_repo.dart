import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

abstract class DocumentsRepo {
  Future<ApiResult<Response>> getDocuments();

  Future<ApiResult<Response>> getMyDocuments();

  Future<ApiResult<Response>> submitDocument(Map<String, dynamic> body);

  Future<ApiResult<Response>> updateDocument(String id, Map<String, dynamic> body);
}
