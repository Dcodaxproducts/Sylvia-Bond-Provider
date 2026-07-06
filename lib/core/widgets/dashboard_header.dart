import 'package:sylvia_bond_provider/imports.dart';

class DashboardHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onSettingsTap;

  const DashboardHeader({this.onNotificationsTap, this.onSettingsTap, super.key});

  @override
  Size get preferredSize => Size.fromHeight(64.sp);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(24.sp, 12.sp, 16.sp, 0),
        child: Row(
          children: <Widget>[
            AppImage(asset: Images.logo, width: 44.sp, height: 44.sp, borderRadius: AppRadius.r12),
            SizedBox(width: 16.sp),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('provider_store_name'.tr, style: context.font16.copyWith(fontWeight: FontWeight.w700)),
                  SizedBox(height: 2.sp),
                  Text(
                    'provider_store_status'.tr,
                    style: context.font12.copyWith(color: context.theme.hintColor),
                  ),
                ],
              ),
            ),
            IconButton.outlined(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(EdgeInsets.zero),
                minimumSize: WidgetStateProperty.all(Size(44.sp, 44.sp)),
                shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: AppRadius.r8)),
              ),
              onPressed: onNotificationsTap,
              icon: Icon(Iconsax.notification, size: 24.sp),
            ),
            IconButton.outlined(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(EdgeInsets.zero),
                minimumSize: WidgetStateProperty.all(Size(44.sp, 44.sp)),
                shape: WidgetStateProperty.all(RoundedRectangleBorder(borderRadius: AppRadius.r8)),
              ),
              onPressed: onSettingsTap,
              icon: Icon(Iconsax.setting_2, size: 24.sp),
            ),
          ],
        ),
      ),
    );
  }
}
