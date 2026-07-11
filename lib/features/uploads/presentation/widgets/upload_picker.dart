import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/widgets/upload_picker_add_button.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/widgets/upload_picker_preview.dart';
import 'package:sylvia_bond_provider/imports.dart';

typedef UploadPickerFilePicker = Future<UploadFileModel?> Function();
typedef UploadPickerChanged = void Function(List<String> urls);

class UploadPicker extends StatefulWidget {
  final String pickerId;
  final UploadFolder folder;
  final String titleKey;
  final String? subtitleKey;
  final int maxFiles;
  final UploadPickerChanged? onChanged;
  final UploadPickerFilePicker? pickFile;

  const UploadPicker({
    required this.pickerId,
    required this.folder,
    required this.titleKey,
    this.subtitleKey,
    this.maxFiles = 5,
    this.onChanged,
    this.pickFile,
    super.key,
  });

  @override
  State<UploadPicker> createState() => _UploadPickerState();
}

class _UploadPickerState extends State<UploadPicker> {
  final ImagePicker _imagePicker = ImagePicker();
  final ValueNotifier<bool> _isPicking = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isPicking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UploadsController>(
      autoRemove: false,
      builder: (UploadsController controller) {
        final List<UploadPickerItemModel> items = controller.itemsFor(widget.pickerId);
        final bool canAdd = controller.canAddFiles(pickerId: widget.pickerId, maxFiles: widget.maxFiles);

        return Container(
          key: ValueKey<String>('upload_picker_${widget.pickerId}'),
          width: double.infinity,
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(widget.titleKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
              if (widget.subtitleKey != null) ...<Widget>[
                SizedBox(height: 4.sp),
                Text(widget.subtitleKey!.tr, style: context.font12.copyWith(color: context.theme.hintColor)),
              ],
              SizedBox(height: 12.sp),
              Wrap(
                spacing: 10.sp,
                runSpacing: 10.sp,
                children: <Widget>[
                  for (final UploadPickerItemModel item in items)
                    UploadPickerPreview(item: item, onRemove: () => _removeItem(controller, item.id)),
                  UploadPickerAddButton(
                    pickerId: widget.pickerId,
                    labelKey: widget.folder.addLabelKey,
                    enabled: canAdd,
                    isPicking: _isPicking,
                    onTap: () => _pickAndUpload(controller),
                  ),
                ],
              ),
              if (!canAdd) ...<Widget>[
                SizedBox(height: 8.sp),
                Text(
                  widget.folder.limitReachedKey.tr,
                  style: context.font12.copyWith(color: context.theme.hintColor),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAndUpload(UploadsController controller) async {
    if (!controller.canAddFiles(pickerId: widget.pickerId, maxFiles: widget.maxFiles) || _isPicking.value) {
      return;
    }

    _isPicking.value = true;
    final UploadFileModel? file = widget.pickFile == null ? await _pickFile() : await widget.pickFile!();
    _isPicking.value = false;
    if (file == null) return;

    await controller.addPickedFile(pickerId: widget.pickerId, maxFiles: widget.maxFiles, file: file);
    widget.onChanged?.call(controller.uploadedUrlsFor(widget.pickerId));
  }

  Future<UploadFileModel?> _pickFile() async {
    return widget.folder.usesDocumentPicker ? await _pickDocumentFile() : await _pickImageFile();
  }

  Future<UploadFileModel?> _pickDocumentFile() async {
    final FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.folder.allowedExtensions,
      allowMultiple: false,
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final PlatformFile file = result.files.single;
    final List<int>? bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) return null;

    return UploadFileModel(
      folder: widget.folder,
      fileName: file.name,
      contentType: _documentContentTypeFor(file.name),
      bytes: bytes,
    );
  }

  Future<UploadFileModel?> _pickImageFile() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (image == null) return null;

    return UploadFileModel(
      folder: widget.folder,
      fileName: _fileNameFor(image),
      contentType: _contentTypeFor(image),
      bytes: await image.readAsBytes(),
    );
  }

  void _removeItem(UploadsController controller, String itemId) {
    controller.removePickedFile(pickerId: widget.pickerId, itemId: itemId);
    widget.onChanged?.call(controller.uploadedUrlsFor(widget.pickerId));
  }

  String _fileNameFor(XFile image) {
    final String name = image.name.trim();
    if (name.isNotEmpty) return name;
    final List<String> pathParts = image.path.split('/');
    final String pathName = pathParts.isEmpty ? '' : pathParts.last.trim();
    return pathName.isEmpty ? 'upload.jpg' : pathName;
  }

  String _contentTypeFor(XFile image) {
    final String? mimeType = image.mimeType;
    if (mimeType != null && mimeType.trim().isNotEmpty) return mimeType;

    final String fileName = _fileNameFor(image).toLowerCase();
    if (fileName.endsWith('.png')) return 'image/png';
    if (fileName.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  String _documentContentTypeFor(String fileName) {
    final String normalizedName = fileName.toLowerCase();
    if (normalizedName.endsWith('.pdf')) return 'application/pdf';
    if (normalizedName.endsWith('.doc')) return 'application/msword';
    if (normalizedName.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    if (normalizedName.endsWith('.png')) return 'image/png';
    if (normalizedName.endsWith('.jpg') || normalizedName.endsWith('.jpeg')) return 'image/jpeg';
    return 'application/octet-stream';
  }
}
