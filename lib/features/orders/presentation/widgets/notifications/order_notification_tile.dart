import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderNotificationTile extends StatelessWidget {
  final OrderNotificationModel notification;

  const OrderNotificationTile({required this.notification, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.card,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 44.sp,
            height: 44.sp,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadius.r12,
            ),
            child: Icon(notification.icon, color: AppColors.primary, size: 22.sp),
          ),
          SizedBox(width: 14.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        notification.titleKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font14.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Text(
                      notification.timeKey.tr,
                      style: context.font10.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.sp),
                Text(
                  notification.bodyKey.tr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          if (notification.unread) ...<Widget>[
            SizedBox(width: 12.sp),
            Container(
              width: 8.sp,
              height: 8.sp,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
    );
  }
}
