import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/value_parser.dart';
import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/data/repository/documents_repo.dart';

import 'documents_service.dart';

class DocumentsServiceImpl implements DocumentsService {
  final DocumentsRepo documentsRepo;

  const DocumentsServiceImpl({required this.documentsRepo});

  @override
  Future<List<DocumentModel>> getDocumentDefinitions() async {
    return _documentsFromResult(await documentsRepo.getDocuments());
  }

  @override
  Future<List<DocumentModel>> getMyDocuments() async {
    return _documentsFromResult(await documentsRepo.getMyDocuments());
  }

  @override
  Future<DocumentSubmissionModel?> submitDocument(SubmitDocumentRequestModel request) async {
    return _submissionFromResult(await documentsRepo.submitDocument(request.toJson()));
  }

  @override
  Future<DocumentSubmissionModel?> updateDocument({required String id, required String fileUrl}) async {
    return _submissionFromResult(
      await documentsRepo.updateDocument(id, <String, dynamic>{'fileUrl': fileUrl}),
    );
  }

  List<DocumentModel> _documentsFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final Object? data = json?['data'];
      if (data is List) {
        return data
            .map(parseMap)
            .where((Map<String, dynamic> item) => item.isNotEmpty)
            .map(DocumentModel.fromJson)
            .where((DocumentModel document) => document.id.isNotEmpty)
            .toList(growable: false);
      }
    }
    return const <DocumentModel>[];
  }

  DocumentSubmissionModel? _submissionFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final Map<String, dynamic> data = parseMap(json?['data']);
      if (data.isNotEmpty) return DocumentSubmissionModel.fromJson(data);
    }
    return null;
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    if (body.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}
