import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:sylvia_bond_provider/core/api/api_client.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/core/utils/endpoints.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/data/repository/uploads_repo.dart';
import 'package:sylvia_bond_provider/features/uploads/data/repository/uploads_repo_impl.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service.dart';
import 'package:sylvia_bond_provider/features/uploads/domain/service/uploads_service_impl.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';

void main() {
  group('uploads API integration', () {
    test('repo calls upload endpoints and writes bytes to presigned url', () async {
      final _RecordingApiClient apiClient = _RecordingApiClient();
      late Uri rawUploadUri;
      late Map<String, String> rawUploadHeaders;
      final Client rawClient = MockClient((Request request) async {
        rawUploadUri = request.url;
        rawUploadHeaders = request.headers;
        return Response('', 200);
      });
      final UploadsRepo repo = UploadsRepoImpl(apiClient: apiClient, rawClient: rawClient);

      await repo.createPresignedUpload(<String, dynamic>{
        'folder': UploadFolder.providerAvatars.apiValue,
        'fileName': 'avatar.png',
        'contentType': 'image/png',
        'sizeBytes': 2,
      });
      await repo.uploadBytes(
        uploadUrl: 'https://storage.example.com/upload/avatar.png',
        bytes: const <int>[1, 2],
        contentType: 'image/png',
      );
      await repo.completeUpload(<String, dynamic>{'uploadId': 'upload-1', 'sizeBytes': 2});

      expect(apiClient.postRequests, <_BodyRequest>[
        _BodyRequest(Endpoints.uploadsPresignedUrl, <String, dynamic>{
          'folder': UploadFolder.providerAvatars.apiValue,
          'fileName': 'avatar.png',
          'contentType': 'image/png',
          'sizeBytes': 2,
        }),
        const _BodyRequest(Endpoints.uploadsComplete, <String, dynamic>{
          'uploadId': 'upload-1',
          'sizeBytes': 2,
        }),
      ]);
      expect(rawUploadUri.toString(), 'https://storage.example.com/upload/avatar.png');
      expect(rawUploadHeaders['Content-Type'], 'image/png');
    });

    test('service uploads file through presigned, raw upload, and complete steps', () async {
      final _StubUploadsRepo repo = _StubUploadsRepo(
        presignedResult: Success<Response>(Response(_presignedEnvelope(), 201)),
        uploadBytesResult: Success<Response>(Response('', 200)),
        completeResult: Success<Response>(Response(_completeEnvelope(), 201)),
      );
      final UploadsService service = UploadsServiceImpl(uploadsRepo: repo);

      final UploadResultModel? result = await service.uploadFile(
        const UploadFileModel(
          folder: UploadFolder.providerAvatars,
          fileName: 'avatar.png',
          contentType: 'image/png',
          bytes: <int>[1, 2],
        ),
      );

      expect(result?.id, 'upload-1');
      expect(result?.publicUrl, 'https://cdn.example.com/provider-avatars/avatar.png');
      expect(repo.presignedBodies.single, <String, dynamic>{
        'folder': 'provider-avatars',
        'fileName': 'avatar.png',
        'contentType': 'image/png',
        'sizeBytes': 2,
      });
      expect(repo.completedBodies.single, <String, dynamic>{'uploadId': 'upload-1', 'sizeBytes': 2});
      expect(repo.uploadedBytes.single, const <int>[1, 2]);
    });

    test('controller exposes upload loading state and result', () async {
      final UploadsController controller = UploadsController(
        uploadsService: const _FakeUploadsService(
          UploadResultModel(id: 'upload-1', publicUrl: 'https://cdn.example.com/avatar.png'),
        ),
      );

      final Future<UploadResultModel?> pendingUpload = controller.uploadFile(
        const UploadFileModel(
          folder: UploadFolder.providerAvatars,
          fileName: 'avatar.png',
          contentType: 'image/png',
          bytes: <int>[1, 2],
        ),
      );
      expect(controller.isUploading, isTrue);
      final UploadResultModel? result = await pendingUpload;

      expect(controller.isUploading, isFalse);
      expect(result?.publicUrl, 'https://cdn.example.com/avatar.png');
    });
  });
}

String _presignedEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'uploadId': 'upload-1',
      'uploadUrl': 'https://storage.example.com/upload/avatar.png',
      'publicUrl': 'https://cdn.example.com/provider-avatars/avatar.png',
    },
  });
}

String _completeEnvelope() {
  return jsonEncode(<String, dynamic>{
    'success': true,
    'data': <String, dynamic>{
      'id': 'upload-1',
      'publicUrl': 'https://cdn.example.com/provider-avatars/avatar.png',
    },
  });
}

class _StubUploadsRepo implements UploadsRepo {
  final ApiResult<Response> presignedResult;
  final ApiResult<Response> uploadBytesResult;
  final ApiResult<Response> completeResult;
  final List<Map<String, dynamic>> presignedBodies = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> completedBodies = <Map<String, dynamic>>[];
  final List<List<int>> uploadedBytes = <List<int>>[];

  _StubUploadsRepo({
    required this.presignedResult,
    required this.uploadBytesResult,
    required this.completeResult,
  });

  @override
  Future<ApiResult<Response>> createPresignedUpload(Map<String, dynamic> body) async {
    presignedBodies.add(body);
    return presignedResult;
  }

  @override
  Future<ApiResult<Response>> uploadBytes({
    required String uploadUrl,
    required List<int> bytes,
    required String contentType,
  }) async {
    uploadedBytes.add(bytes);
    return uploadBytesResult;
  }

  @override
  Future<ApiResult<Response>> completeUpload(Map<String, dynamic> body) async {
    completedBodies.add(body);
    return completeResult;
  }
}

class _FakeUploadsService implements UploadsService {
  final UploadResultModel result;

  const _FakeUploadsService(this.result);

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async {
    await Future<void>.delayed(Duration.zero);
    return result;
  }
}

class _RecordingApiClient implements ApiClient {
  final List<_BodyRequest> postRequests = <_BodyRequest>[];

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
  }) async => Success<Response>(Response('{}', 200));

  @override
  Future<ApiResult<Response>> patch(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async => Success<Response>(Response('{}', 200));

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
  final String url;
  final Map<String, dynamic> body;

  const _BodyRequest(this.url, this.body);

  @override
  bool operator ==(Object other) {
    return other is _BodyRequest && other.url == url && _mapsEqual(other.body, body);
  }

  @override
  int get hashCode => Object.hash(url, body.length);
}

bool _mapsEqual(Map<String, dynamic> left, Map<String, dynamic> right) {
  if (left.length != right.length) return false;
  for (final MapEntry<String, dynamic> entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}
