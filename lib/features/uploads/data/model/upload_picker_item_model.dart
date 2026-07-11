import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_picker_item_status.dart';

class UploadPickerItemModel {
  final String id;
  final String fileName;
  final String contentType;
  final List<int> bytes;
  final UploadPickerItemStatus status;
  final String publicUrl;
  final String errorKey;

  const UploadPickerItemModel({
    required this.id,
    required this.fileName,
    required this.contentType,
    required this.bytes,
    required this.status,
    this.publicUrl = '',
    this.errorKey = '',
  });

  bool get isUploading => status == UploadPickerItemStatus.uploading;

  bool get isUploaded => status == UploadPickerItemStatus.uploaded && publicUrl.isNotEmpty;

  bool get isFailed => status == UploadPickerItemStatus.failed;

  bool get isImage => contentType.toLowerCase().startsWith('image/');

  UploadPickerItemModel copyWith({UploadPickerItemStatus? status, String? publicUrl, String? errorKey}) {
    return UploadPickerItemModel(
      id: id,
      fileName: fileName,
      contentType: contentType,
      bytes: bytes,
      status: status ?? this.status,
      publicUrl: publicUrl ?? this.publicUrl,
      errorKey: errorKey ?? this.errorKey,
    );
  }
}
