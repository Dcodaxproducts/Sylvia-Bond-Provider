import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/documents/data/enum/document_status.dart';
import 'package:sylvia_bond_provider/features/documents/data/model/models.dart';
import 'package:sylvia_bond_provider/features/documents/data/repository/documents_repo.dart';
import 'package:sylvia_bond_provider/features/documents/data/repository/documents_repo_impl.dart';
import 'package:sylvia_bond_provider/features/documents/domain/binding/documents_binding.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service.dart';
import 'package:sylvia_bond_provider/features/documents/domain/service/documents_service_impl.dart';
import 'package:sylvia_bond_provider/features/documents/presentation/controller/documents_controller.dart';

void main() {
  group('provider documents API integration', () {
    test('repo calls all provider document endpoints with primitive maps', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      final DocumentsRepo repo = DocumentsRepoImpl(apiClient: apiClient);

      await repo.getDocuments();
      await repo.getMyDocuments();
      await repo.submitDocument(<String, dynamic>{
        'documentId': 'doc-1',
        'fileUrl': 'provider-documents/license.pdf',
      });
      await repo.updateDocument('submission-1', <String, dynamic>{
        'fileUrl': 'provider-documents/license-updated.pdf',
      });

      expect(apiClient.getRequests, <String>[Endpoints.providerDocuments, Endpoints.providerDocumentsMy]);
      expect(apiClient.postRequests, <_BodyRequest>[
        const _BodyRequest(Endpoints.providerDocuments, <String, dynamic>{
          'documentId': 'doc-1',
          'fileUrl': 'provider-documents/license.pdf',
        }),
      ]);
      expect(apiClient.patchRequests, <_BodyRequest>[
        const _BodyRequest('${Endpoints.providerDocuments}/submission-1', <String, dynamic>{
          'fileUrl': 'provider-documents/license-updated.pdf',
        }),
      ]);
    });

    test('submit request serializes the provider document DTO', () {
      const SubmitDocumentRequestModel request = SubmitDocumentRequestModel(
        documentId: 'doc-1',
        fileUrl: 'provider-documents/license.pdf',
      );

      expect(request.toJson(), <String, dynamic>{
        'documentId': 'doc-1',
        'fileUrl': 'provider-documents/license.pdf',
      });
    });

    test('service parses definitions, provider submissions, submit, and update responses', () async {
      final _RecordingDocumentsRepo repo = _RecordingDocumentsRepo();
      final DocumentsService service = DocumentsServiceImpl(documentsRepo: repo);

      final List<DocumentModel> definitions = await service.getDocumentDefinitions();
      final List<DocumentModel> documents = await service.getMyDocuments();
      final DocumentSubmissionModel? submitted = await service.submitDocument(
        const SubmitDocumentRequestModel(documentId: 'doc-2', fileUrl: 'provider-documents/tax.pdf'),
      );
      final DocumentSubmissionModel? updated = await service.updateDocument(
        id: 'submission-1',
        fileUrl: 'provider-documents/license-updated.pdf',
      );

      expect(definitions.single.id, 'doc-1');
      expect(definitions.single.name, 'Business License');
      expect(definitions.single.isRequired, isTrue);
      expect(documents, hasLength(2));
      expect(documents.first.submission?.status, DocumentStatus.approved);
      expect(documents.last.isSubmitted, isFalse);
      expect(submitted?.documentId, 'doc-2');
      expect(submitted?.status, DocumentStatus.pending);
      expect(updated?.id, 'submission-1');
      expect(updated?.fileUrl, 'provider-documents/license-updated.pdf');
      expect(repo.submitBodies.single, <String, dynamic>{
        'documentId': 'doc-2',
        'fileUrl': 'provider-documents/tax.pdf',
      });
      expect(repo.updateBodies.single, <String, dynamic>{
        'fileUrl': 'provider-documents/license-updated.pdf',
      });
    });

    test('controller owns document loading, submit, and update state', () async {
      final DocumentsController controller = DocumentsController(
        documentsService: DocumentsServiceImpl(documentsRepo: _RecordingDocumentsRepo()),
      );

      await controller.loadDocuments();

      expect(controller.hasLoaded, isTrue);
      expect(controller.isLoading, isFalse);
      expect(controller.documentDefinitions.single.id, 'doc-1');
      expect(controller.documents, hasLength(2));

      final bool submitted = await controller.submitDocument(
        const SubmitDocumentRequestModel(documentId: 'doc-2', fileUrl: 'provider-documents/tax.pdf'),
      );
      final bool updated = await controller.updateDocument(
        submissionId: 'submission-1',
        fileUrl: 'provider-documents/license-updated.pdf',
      );

      expect(submitted, isTrue);
      expect(updated, isTrue);
      expect(controller.submittingDocumentId, isNull);
      expect(controller.updatingSubmissionId, isNull);
      expect(controller.documents.last.submission?.fileUrl, 'provider-documents/tax.pdf');
      expect(controller.documents.first.submission?.fileUrl, 'provider-documents/license-updated.pdf');
      expect(controller.documents.first.submission?.status, DocumentStatus.pending);
    });

    test('binding resolves the complete documents feature chain', () {
      Get.reset();
      Get.put<ApiClient>(_RecordingApiClient());

      DocumentsBinding().dependencies();

      expect(Get.find<DocumentsRepo>(), isA<DocumentsRepoImpl>());
      expect(Get.find<DocumentsService>(), isA<DocumentsServiceImpl>());
      expect(Get.find<DocumentsController>(), isA<DocumentsController>());
      Get.reset();
    });
  });
}

class _RecordingDocumentsRepo implements DocumentsRepo {
  final List<Map<String, dynamic>> submitBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> updateBodies = <Map<String, dynamic>>[];

  @override
  Future<ApiResult<Response>> getDocuments() async =>
      Success<Response>(Response(_definitionsEnvelope(), 200));

  @override
  Future<ApiResult<Response>> getMyDocuments() async =>
      Success<Response>(Response(_myDocumentsEnvelope(), 200));

  @override
  Future<ApiResult<Response>> submitDocument(Map<String, dynamic> body) async {
    submitBodies.add(body);
    return Success<Response>(Response(_submittedEnvelope(), 201));
  }

  @override
  Future<ApiResult<Response>> updateDocument(String id, Map<String, dynamic> body) async {
    updateBodies.add(body);
    return Success<Response>(Response(_updatedEnvelope(), 200));
  }
}

class _RecordingApiClient implements ApiClient {
  final List<String> getRequests = <String>[];
  final List<_BodyRequest> postRequests = <_BodyRequest>[];
  final List<_BodyRequest> patchRequests = <_BodyRequest>[];

  @override
  String? token;

  @override
  Future<void> cancelRequest() async {}

  @override
  Future<ApiResult<Response>> delete(String url, {Map<String, String>? headers}) async =>
      Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> get(
    String uri, {
    Map<String, String>? headers,
    Map<String, String>? queryParams,
  }) async {
    getRequests.add(uri);
    return Success<Response>(Response('{"success":true,"data":[]}', 200));
  }

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    patchRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{}', 200));
  }

  @override
  Future<ApiResult<Response>> post(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    postRequests.add(_BodyRequest(url, body));
    return Success<Response>(Response('{}', 201));
  }

  @override
  Future<ApiResult<Response>> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

  @override
  void updateHeader(String token, String languageCode) {}
}

class _BodyRequest {
  final String uri;
  final Map<String, dynamic> body;

  const _BodyRequest(this.uri, this.body);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BodyRequest &&
          runtimeType == other.runtimeType &&
          uri == other.uri &&
          _mapEquals(body, other.body);

  @override
  int get hashCode => Object.hash(uri, Object.hashAll(body.entries));
}

bool _mapEquals(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}

String _definitionsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{'id': 'doc-1', 'name': 'Business License', 'isRequired': true, 'isActive': true},
    ],
  });
}

String _myDocumentsEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'doc-1',
        'name': 'Business License',
        'isRequired': true,
        'isSubmitted': true,
        'submission': <String, dynamic>{
          'id': 'submission-1',
          'fileUrl': 'provider-documents/license.pdf',
          'status': 'APPROVED',
          'createdAt': '2026-07-01T00:00:00.000Z',
          'updatedAt': '2026-07-02T00:00:00.000Z',
        },
      },
      <String, dynamic>{
        'id': 'doc-2',
        'name': 'Tax Certificate',
        'isRequired': false,
        'isSubmitted': false,
        'submission': null,
      },
    ],
  });
}

String _submittedEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'submission-2',
      'providerProfileId': 'profile-1',
      'documentTypeId': 'doc-2',
      'fileUrl': 'provider-documents/tax.pdf',
      'status': 'PENDING',
      'documentType': <String, dynamic>{'id': 'doc-2', 'name': 'Tax Certificate', 'isRequired': false},
    },
  });
}

String _updatedEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'submission-1',
      'fileUrl': 'provider-documents/license-updated.pdf',
      'status': 'PENDING',
      'documentType': <String, dynamic>{'id': 'doc-1', 'name': 'Business License', 'isRequired': true},
    },
  });
}
