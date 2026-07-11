class SubmitDocumentRequestModel {
  final String documentId;
  final String fileUrl;

  const SubmitDocumentRequestModel({required this.documentId, required this.fileUrl});

  Map<String, dynamic> toJson() => <String, dynamic>{'documentId': documentId, 'fileUrl': fileUrl};
}
