import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/data/repository/uploads_repo.dart';

import 'uploads_service.dart';

class UploadsServiceImpl implements UploadsService {
  final UploadsRepo uploadsRepo;

  const UploadsServiceImpl({required this.uploadsRepo});

  @override
  Future<UploadResultModel?> uploadFile(UploadFileModel file) async {
    final Map<String, dynamic>? presignedData = _dataFromResult(
      await uploadsRepo.createPresignedUpload(file.toPresignedJson()),
    );
    if (presignedData == null) return null;

    final PresignedUploadModel presignedUpload = PresignedUploadModel.fromJson(presignedData);
    if (!presignedUpload.canUpload) return null;

    final ApiResult<Response> bytesResult = await uploadsRepo.uploadBytes(
      uploadUrl: presignedUpload.uploadUrl,
      bytes: file.bytes,
      contentType: file.contentType,
    );
    if (bytesResult is! Success<Response>) return null;

    final Map<String, dynamic>? completedData = _dataFromResult(
      await uploadsRepo.completeUpload(<String, dynamic>{
        'uploadId': presignedUpload.uploadId,
        'sizeBytes': file.sizeBytes,
      }),
    );
    if (completedData == null) {
      if (presignedUpload.publicUrl.isEmpty) return null;
      return UploadResultModel(id: presignedUpload.uploadId, publicUrl: presignedUpload.publicUrl);
    }

    final UploadResultModel result = UploadResultModel.fromJson(
      completedData,
      fallbackId: presignedUpload.uploadId,
      fallbackPublicUrl: presignedUpload.publicUrl,
    );
    return result.publicUrl.isEmpty ? null : result;
  }

  Map<String, dynamic>? _dataFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? json = _decodeResponse(response.body);
      final Object? data = json?['data'];
      if (data is Map<String, dynamic>) return data;
      if (data is Map) return Map<String, dynamic>.from(data);
    }
    return null;
  }

  Map<String, dynamic>? _decodeResponse(String body) {
    if (body.isEmpty) return null;
    final Object? decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    return null;
  }
}
