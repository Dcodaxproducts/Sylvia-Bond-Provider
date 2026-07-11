import 'package:sylvia_bond_provider/core/utils/value_parser.dart';
import 'package:sylvia_bond_provider/features/documents/data/enum/document_status.dart';

class DocumentSubmissionModel {
  final String id;
  final String providerProfileId;
  final String documentId;
  final String fileUrl;
  final DocumentStatus status;
  final String rawStatus;
  final String createdAt;
  final String updatedAt;

  const DocumentSubmissionModel({
    required this.id,
    this.providerProfileId = '',
    this.documentId = '',
    this.fileUrl = '',
    this.status = DocumentStatus.unknown,
    this.rawStatus = 'UNKNOWN',
    this.createdAt = '',
    this.updatedAt = '',
  });

  factory DocumentSubmissionModel.fromJson(Map<String, dynamic> json, {String documentId = ''}) {
    final Map<String, dynamic> documentType = parseMap(json['documentType']);
    final String rawStatus = parseStringValue(json['status'], 'UNKNOWN').toUpperCase();

    return DocumentSubmissionModel(
      id: parseStringValue(json['id']),
      providerProfileId: parseStringValue(json['providerProfileId']),
      documentId: parseStringValue(json['documentTypeId'] ?? documentType['id'], documentId),
      fileUrl: parseStringValue(json['fileUrl']),
      status: _statusFromRaw(rawStatus),
      rawStatus: rawStatus,
      createdAt: parseStringValue(json['createdAt']),
      updatedAt: parseStringValue(json['updatedAt']),
    );
  }
}

DocumentStatus _statusFromRaw(String rawStatus) {
  for (final DocumentStatus status in DocumentStatus.values) {
    if (status.apiValue == rawStatus) return status;
  }
  return DocumentStatus.unknown;
}
