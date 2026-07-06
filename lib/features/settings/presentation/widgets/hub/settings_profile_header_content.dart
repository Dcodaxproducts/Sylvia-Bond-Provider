import 'package:sylvia_bond_provider/imports.dart';

class SettingsProfileHeaderContent extends StatelessWidget {
  final String displayName;
  final String handle;
  final String memberSinceKey;
  final String avatarUrl;

  const SettingsProfileHeaderContent({
    required this.displayName,
    required this.handle,
    required this.memberSinceKey,
    required this.avatarUrl,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasAvatar = avatarUrl.trim().isNotEmpty;

    return Column(
      children: <Widget>[
        Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: 86.sp,
              height: 86.sp,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE8F3F1),
                border: Border.all(color: context.theme.dividerColor),
              ),
              child: hasAvatar
                  ? AppImage(
                      url: avatarUrl,
                      width: 86.sp,
                      height: 86.sp,
                      borderRadius: BorderRadius.circular(43.sp),
                    )
                  : Icon(Iconsax.user, color: const Color(0xFF2F5D62), size: 42.sp),
            ),
            Positioned(
              right: 0,
              bottom: 4.sp,
              child: Container(
                width: 27.sp,
                height: 27.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.theme.cardColor, width: 3.sp),
                ),
                child: Icon(Iconsax.edit_2, color: Colors.white, size: 13.sp),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.sp),
        Text(displayName.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
        SizedBox(height: 3.sp),
        Text(
          handle,
          style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 6.sp),
        Text(
          memberSinceKey.tr,
          style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
