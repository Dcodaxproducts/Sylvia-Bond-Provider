import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DocumentsController extends GetxController implements GetxService {
  final DocumentsService documentsService;

  DocumentsController({required this.documentsService});

  static DocumentsController get find => Get.find<DocumentsController>();

  List<DocumentModel> _documentDefinitions = const <DocumentModel>[];
  List<DocumentModel> get documentDefinitions => _documentDefinitions;

  List<DocumentModel> _documents = const <DocumentModel>[];
  List<DocumentModel> get documents => _documents;

  List<DocumentModel> get availableDocuments {
    final Map<String, DocumentModel> submissionsByDocumentId = <String, DocumentModel>{
      for (final DocumentModel document in _documents) document.id: document,
    };
    final Set<String> definitionIds = _documentDefinitions
        .map((DocumentModel document) => document.id)
        .toSet();
    final List<DocumentModel> mergedDocuments = <DocumentModel>[
      for (final DocumentModel definition in _documentDefinitions)
        if (definition.isActive) submissionsByDocumentId[definition.id] ?? definition,
      for (final DocumentModel document in _documents)
        if (document.isActive && !definitionIds.contains(document.id)) document,
    ];
    return List<DocumentModel>.unmodifiable(mergedDocuments);
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  String? _submittingDocumentId;
  String? get submittingDocumentId => _submittingDocumentId;

  String? _updatingSubmissionId;
  String? get updatingSubmissionId => _updatingSubmissionId;

  Future<void> loadDocuments() async {
    _isLoading = true;
    update();

    final List<List<DocumentModel>> results = await Future.wait<List<DocumentModel>>(
      <Future<List<DocumentModel>>>[
        documentsService.getDocumentDefinitions(),
        documentsService.getMyDocuments(),
      ],
    );
    _documentDefinitions = results[0];
    _documents = results[1];
    _hasLoaded = true;
    _isLoading = false;
    update();
  }

  Future<bool> submitDocument(SubmitDocumentRequestModel request) async {
    _submittingDocumentId = request.documentId;
    update();

    final DocumentSubmissionModel? submission = await documentsService.submitDocument(request);
    _submittingDocumentId = null;
    if (submission == null) {
      update();
      return false;
    }

    _replaceSubmission(submission);
    update();
    return true;
  }

  Future<bool> updateDocument({required String submissionId, required String fileUrl}) async {
    _updatingSubmissionId = submissionId;
    update();

    final DocumentSubmissionModel? submission = await documentsService.updateDocument(
      id: submissionId,
      fileUrl: fileUrl,
    );
    _updatingSubmissionId = null;
    if (submission == null) {
      update();
      return false;
    }

    _replaceSubmission(submission);
    update();
    return true;
  }

  void _replaceSubmission(DocumentSubmissionModel submission) {
    final int index = _documents.indexWhere(
      (DocumentModel document) =>
          document.id == submission.documentId || document.submission?.id == submission.id,
    );
    if (index >= 0) {
      final List<DocumentModel> nextDocuments = List<DocumentModel>.from(_documents);
      nextDocuments[index] = nextDocuments[index].copyWith(isSubmitted: true, submission: submission);
      _documents = nextDocuments;
      return;
    }

    final DocumentModel? definition = _definitionFor(submission.documentId);
    if (definition == null) return;
    _documents = <DocumentModel>[
      ..._documents,
      definition.copyWith(isSubmitted: true, submission: submission),
    ];
  }

  DocumentModel? _definitionFor(String documentId) {
    for (final DocumentModel definition in _documentDefinitions) {
      if (definition.id == documentId) return definition;
    }
    return null;
  }
}
