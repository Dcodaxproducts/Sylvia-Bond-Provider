import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

class UploadResultModel {
  final String id;
  final String publicUrl;

  const UploadResultModel({required this.id, required this.publicUrl});

  factory UploadResultModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackId = '',
    String fallbackPublicUrl = '',
  }) {
    return UploadResultModel(
      id: parseStringValue(json['id'], parseStringValue(json['uploadId'], fallbackId)),
      publicUrl: parseStringValue(
        json['publicUrl'],
        parseStringValue(
          json['fileUrl'],
          parseStringValue(json['downloadUrl'], parseStringValue(json['url'], fallbackPublicUrl)),
        ),
      ),
    );
  }
}
