import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';

class UploadFileModel {
  final UploadFolder folder;
  final String fileName;
  final String contentType;
  final List<int> bytes;

  const UploadFileModel({
    required this.folder,
    required this.fileName,
    required this.contentType,
    required this.bytes,
  });

  int get sizeBytes => bytes.length;

  Map<String, dynamic> toPresignedJson() {
    return <String, dynamic>{
      'folder': folder.apiValue,
      'fileName': fileName,
      'contentType': contentType,
      'sizeBytes': sizeBytes,
    };
  }
}
