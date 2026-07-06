import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:sylvia_bond_provider/features/uploads/data/enum/upload_folder.dart';
import 'package:sylvia_bond_provider/features/uploads/data/model/models.dart';
import 'package:sylvia_bond_provider/features/uploads/presentation/controller/uploads_controller.dart';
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
                    _UploadPickerPreview(item: item, onRemove: () => _removeItem(controller, item.id)),
                  _UploadPickerAddButton(
                    pickerId: widget.pickerId,
                    enabled: canAdd,
                    isPicking: _isPicking,
                    onTap: () => _pickAndUpload(controller),
                  ),
                ],
              ),
              if (!canAdd) ...<Widget>[
                SizedBox(height: 8.sp),
                Text(
                  'media_limit_reached'.tr,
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
    final UploadFileModel? file = widget.pickFile == null ? await _pickImageFile() : await widget.pickFile!();
    _isPicking.value = false;
    if (file == null) return;

    await controller.addPickedFile(pickerId: widget.pickerId, maxFiles: widget.maxFiles, file: file);
    widget.onChanged?.call(controller.uploadedUrlsFor(widget.pickerId));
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
}

class _UploadPickerAddButton extends StatelessWidget {
  final String pickerId;
  final bool enabled;
  final ValueNotifier<bool> isPicking;
  final VoidCallback onTap;

  const _UploadPickerAddButton({
    required this.pickerId,
    required this.enabled,
    required this.isPicking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isPicking,
      builder: (BuildContext context, bool picking, Widget? child) {
        return InkWell(
          key: ValueKey<String>('upload_picker_add_$pickerId'),
          borderRadius: AppRadius.r12,
          onTap: enabled && !picking ? onTap : null,
          child: Container(
            width: 96.sp,
            height: 96.sp,
            decoration: BoxDecoration(
              color: context.theme.scaffoldBackgroundColor,
              borderRadius: AppRadius.r12,
              border: Border.all(color: context.theme.dividerColor),
            ),
            child: picking
                ? const Loading(size: 20)
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Iconsax.add,
                        size: 22.sp,
                        color: enabled ? AppColors.primary : context.theme.hintColor,
                      ),
                      SizedBox(height: 6.sp),
                      Text(
                        'add_media'.tr,
                        style: context.font12.copyWith(
                          color: enabled ? AppColors.primary : context.theme.hintColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _UploadPickerPreview extends StatelessWidget {
  final UploadPickerItemModel item;
  final VoidCallback onRemove;

  const _UploadPickerPreview({required this.item, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey<String>('upload_picker_item_${item.id}'),
      width: 112.sp,
      padding: EdgeInsets.all(8.sp),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: AppRadius.r12,
        border: Border.all(
          color: item.isFailed ? context.theme.colorScheme.error : context.theme.dividerColor,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              ClipRRect(
                borderRadius: AppRadius.r8,
                child: Image.memory(
                  Uint8List.fromList(item.bytes),
                  width: 96.sp,
                  height: 70.sp,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => AppImageError(width: 96.sp, height: 70.sp),
                ),
              ),
              PositionedDirectional(
                top: 4.sp,
                end: 4.sp,
                child: InkWell(
                  key: ValueKey<String>('upload_picker_remove_${item.id}'),
                  borderRadius: AppRadius.r100,
                  onTap: onRemove,
                  child: Container(
                    width: 24.sp,
                    height: 24.sp,
                    decoration: BoxDecoration(color: context.theme.cardColor, shape: BoxShape.circle),
                    child: Icon(Iconsax.close_circle, size: 16.sp, color: context.theme.hintColor),
                  ),
                ),
              ),
              if (item.isUploading)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: AppRadius.r8,
                    ),
                    child: const Center(child: Loading(size: 18, color: Colors.white)),
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.sp),
          Text(
            item.fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.font12.copyWith(fontWeight: FontWeight.w500),
          ),
          if (item.isFailed) ...<Widget>[
            SizedBox(height: 2.sp),
            Text(
              item.errorKey.tr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.font10.copyWith(color: context.theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
