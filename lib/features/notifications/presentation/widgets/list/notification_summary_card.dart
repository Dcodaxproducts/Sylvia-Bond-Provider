import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationSummaryCard extends StatelessWidget {
  const NotificationSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationsController>(
      autoRemove: false,
      builder: (NotificationsController controller) {
        return Container(
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42.sp,
                height: 42.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: AppRadius.r12,
                ),
                child: Icon(Iconsax.notification, color: AppColors.primary, size: 22.sp),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('notifications'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 3.sp),
                    Text(
                      '${controller.unreadCount} ${'unread'.tr}',
                      style: context.font12.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const ValueKey<String>('notifications_mark_all_read_button'),
                onPressed: controller.unreadCount == 0
                    ? null
                    : () async => await controller.markAllNotificationsRead(),
                child: Text('mark_all_read'.tr),
              ),
            ],
          ),
        );
      },
    );
  }
}
