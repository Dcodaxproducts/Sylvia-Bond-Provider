import 'dart:typed_data';

import 'package:sylvia_bond_provider/features/uploads/data/model/upload_picker_item_model.dart';
import 'package:sylvia_bond_provider/imports.dart';

class UploadPickerPreview extends StatelessWidget {
  final UploadPickerItemModel item;
  final VoidCallback onRemove;

  const UploadPickerPreview({required this.item, required this.onRemove, super.key});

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
              item.isImage
                  ? ClipRRect(
                      borderRadius: AppRadius.r8,
                      child: Image.memory(
                        Uint8List.fromList(item.bytes),
                        width: 96.sp,
                        height: 70.sp,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => AppImageError(width: 96.sp, height: 70.sp),
                      ),
                    )
                  : Container(
                      width: 96.sp,
                      height: 70.sp,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: AppRadius.r8,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Iconsax.document_text,
                        key: ValueKey<String>('upload_picker_document_icon_${item.id}'),
                        size: 30.sp,
                        color: AppColors.primary,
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
          if (!item.isImage) ...<Widget>[
            SizedBox(height: 2.sp),
            Text(
              item.contentType,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font10.copyWith(color: context.theme.hintColor),
            ),
          ],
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
