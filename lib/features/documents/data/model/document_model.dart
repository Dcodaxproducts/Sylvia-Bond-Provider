import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

import 'document_submission_model.dart';

class DocumentModel {
  final String id;
  final String name;
  final bool isRequired;
  final bool isActive;
  final bool isSubmitted;
  final DocumentSubmissionModel? submission;

  const DocumentModel({
    required this.id,
    required this.name,
    this.isRequired = false,
    this.isActive = true,
    this.isSubmitted = false,
    this.submission,
  });

  factory DocumentModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> submissionJson = parseMap(json['submission']);
    final DocumentSubmissionModel? submission = submissionJson.isEmpty
        ? null
        : DocumentSubmissionModel.fromJson(submissionJson, documentId: parseStringValue(json['id']));

    return DocumentModel(
      id: parseStringValue(json['id']),
      name: parseStringValue(json['name']),
      isRequired: parseBoolValue(json['isRequired']),
      isActive: parseBoolValue(json['isActive'], true),
      isSubmitted: parseBoolValue(json['isSubmitted'], submission != null),
      submission: submission,
    );
  }

  DocumentModel copyWith({
    String? id,
    String? name,
    bool? isRequired,
    bool? isActive,
    bool? isSubmitted,
    DocumentSubmissionModel? submission,
  }) {
    return DocumentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      isRequired: isRequired ?? this.isRequired,
      isActive: isActive ?? this.isActive,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      submission: submission ?? this.submission,
    );
  }
}
