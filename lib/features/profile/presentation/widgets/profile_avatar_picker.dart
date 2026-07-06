import 'package:sylvia_bond_provider/imports.dart';

class ProfileAvatarPicker extends StatelessWidget {
  final String avatarUrl;
  final VoidCallback onTap;
  final bool isLoading;

  const ProfileAvatarPicker({
    required this.avatarUrl,
    required this.onTap,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAvatar = avatarUrl.trim().isNotEmpty;

    return Center(
      child: Semantics(
        button: true,
        label: 'update_avatar'.tr,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            key: const ValueKey<String>('profile_avatar_picker'),
            customBorder: const CircleBorder(),
            onTap: isLoading ? null : onTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Container(
                  width: 96.sp,
                  height: 96.sp,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE8F3F1),
                    border: Border.all(color: context.theme.dividerColor),
                  ),
                  child: hasAvatar
                      ? AppImage(
                          url: avatarUrl,
                          width: 96.sp,
                          height: 96.sp,
                          borderRadius: BorderRadius.circular(48.sp),
                        )
                      : Icon(Iconsax.user, color: const Color(0xFF2F5D62), size: 44.sp),
                ),
                Positioned(
                  right: 0,
                  bottom: 5.sp,
                  child: Container(
                    width: 30.sp,
                    height: 30.sp,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.theme.cardColor, width: 3.sp),
                    ),
                    child: Icon(Iconsax.edit_2, color: Colors.white, size: 14.sp),
                  ),
                ),
                if (isLoading)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: SizedBox(
                          width: 22.sp,
                          height: 22.sp,
                          child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
