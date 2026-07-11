import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';

import 'documents_repo.dart';

class DocumentsRepoImpl implements DocumentsRepo {
  final ApiClient apiClient;

  const DocumentsRepoImpl({required this.apiClient});

  @override
  Future<ApiResult<Response>> getDocuments() async => await apiClient.get(Endpoints.providerDocuments);

  @override
  Future<ApiResult<Response>> getMyDocuments() async => await apiClient.get(Endpoints.providerDocumentsMy);

  @override
  Future<ApiResult<Response>> submitDocument(Map<String, dynamic> body) async =>
      await apiClient.post(Endpoints.providerDocuments, body);

  @override
  Future<ApiResult<Response>> updateDocument(String id, Map<String, dynamic> body) async =>
      await apiClient.patch('${Endpoints.providerDocuments}/$id', body);
}
