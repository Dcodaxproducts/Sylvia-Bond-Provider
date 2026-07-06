import 'package:sylvia_bond_provider/features/notifications/presentation/view/notifications_screen.dart';
import 'package:sylvia_bond_provider/imports.dart';

class DashboardNotificationButton extends StatelessWidget {
  final Key buttonKey;
  final bool showUnreadDot;

  const DashboardNotificationButton({required this.buttonKey, this.showUnreadDot = true, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.theme.cardColor,
      borderRadius: AppRadius.r12,
      child: InkWell(
        key: buttonKey,
        borderRadius: AppRadius.r12,
        onTap: () => AppNav.push(const NotificationsScreen()),
        child: Container(
          width: 40.sp,
          height: 40.sp,
          decoration: BoxDecoration(
            borderRadius: AppRadius.r12,
            border: Border.all(color: context.theme.dividerColor.withValues(alpha: 0.45)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Icon(Iconsax.notification, color: context.theme.iconTheme.color, size: 22.sp),
              if (showUnreadDot)
                Positioned(
                  right: 11.sp,
                  top: 9.sp,
                  child: Container(
                    width: 5.sp,
                    height: 5.sp,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
