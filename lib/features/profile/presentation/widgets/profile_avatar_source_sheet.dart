import 'package:image_picker/image_picker.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ProfileAvatarSourceSheet extends StatelessWidget {
  const ProfileAvatarSourceSheet._();

  static Future<ImageSource?> show() {
    return showModalBottomSheet<ImageSource>(
      context: Get.context!,
      builder: (_) => const ProfileAvatarSourceSheet._(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          key: const ValueKey<String>('profile_avatar_source_sheet'),
          padding: AppPadding.p16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40.sp,
                  height: 5.sp,
                  decoration: BoxDecoration(color: context.theme.dividerColor, borderRadius: AppRadius.r4),
                ),
              ),
              SizedBox(height: 18.sp),
              Text('update_avatar'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 14.sp),
              _ProfileAvatarSourceTile(
                key: const ValueKey<String>('profile_avatar_source_camera'),
                icon: Iconsax.camera,
                titleKey: 'take_photo',
                onTap: () => AppNav.back(result: ImageSource.camera),
              ),
              _ProfileAvatarSourceTile(
                key: const ValueKey<String>('profile_avatar_source_gallery'),
                icon: Iconsax.gallery,
                titleKey: 'choose_from_gallery',
                onTap: () => AppNav.back(result: ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatarSourceTile extends StatelessWidget {
  final IconData icon;
  final String titleKey;
  final VoidCallback onTap;

  const _ProfileAvatarSourceTile({
    required this.icon,
    required this.titleKey,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.r12,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.sp),
          child: Row(
            children: <Widget>[
              Container(
                width: 40.sp,
                height: 40.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 20.sp),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Text(titleKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w500)),
              ),
              Icon(Iconsax.arrow_right_3, size: 16.sp, color: context.theme.hintColor),
            ],
          ),
        ),
      ),
    );
  }
}
