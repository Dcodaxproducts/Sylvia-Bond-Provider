import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

class PresignedUploadModel {
  final String uploadId;
  final String uploadUrl;
  final String publicUrl;

  const PresignedUploadModel({required this.uploadId, required this.uploadUrl, required this.publicUrl});

  factory PresignedUploadModel.fromJson(Map<String, dynamic> json) {
    return PresignedUploadModel(
      uploadId: parseStringValue(json['uploadId'], parseStringValue(json['id'])),
      uploadUrl: parseStringValue(
        json['uploadUrl'],
        parseStringValue(json['presignedUrl'], parseStringValue(json['signedUrl'])),
      ),
      publicUrl: parseStringValue(
        json['publicUrl'],
        parseStringValue(json['fileUrl'], parseStringValue(json['downloadUrl'])),
      ),
    );
  }

  bool get canUpload => uploadId.isNotEmpty && uploadUrl.isNotEmpty;
}
