import '../../data/model/models.dart';

abstract class DocumentsService {
  Future<List<DocumentModel>> getDocumentDefinitions();

  Future<List<DocumentModel>> getMyDocuments();

  Future<DocumentSubmissionModel?> submitDocument(SubmitDocumentRequestModel request);

  Future<DocumentSubmissionModel?> updateDocument({required String id, required String fileUrl});
}
