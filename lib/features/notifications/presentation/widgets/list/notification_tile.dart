import 'package:sylvia_bond_provider/features/notifications/data/model/models.dart';
import 'package:sylvia_bond_provider/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;

  const NotificationTile({required this.notification, super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.theme.cardColor,
      borderRadius: AppRadius.r16,
      child: InkWell(
        key: ValueKey<String>('notification_tile_${notification.id}'),
        borderRadius: AppRadius.r16,
        onTap: notification.isRead
            ? null
            : () async => await NotificationsController.find.markNotificationRead(notification.id),
        child: Container(
          padding: AppPadding.only(left: 14, top: 14, right: 14, bottom: 14),
          decoration: BoxDecoration(
            borderRadius: AppRadius.r16,
            border: Border.all(color: context.theme.dividerColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40.sp,
                height: 40.sp,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: AppRadius.r12,
                ),
                child: Icon(notification.type.icon, color: AppColors.primary, size: 21.sp),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.font14.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (!notification.isRead) ...<Widget>[
                          SizedBox(width: 8.sp),
                          Container(
                            width: 7.sp,
                            height: 7.sp,
                            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 5.sp),
                    Text(
                      notification.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.font12.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
