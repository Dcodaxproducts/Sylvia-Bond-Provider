import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RecentOrderTile extends StatelessWidget {
  final HomeRecentOrderModel order;

  const RecentOrderTile({required this.order, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.only(left: 12, top: 12, right: 12, bottom: 12),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r12,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44.sp,
            height: 44.sp,
            decoration: BoxDecoration(
              color: order.accentColor.withValues(alpha: 0.10),
              borderRadius: AppRadius.r8,
            ),
            child: Icon(order.thumbnailIcon, color: order.accentColor, size: 22.sp),
          ),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  order.titleKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font14.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4.sp),
                Text(
                  order.metaKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font10.copyWith(color: context.theme.hintColor),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.sp),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(order.amount, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 4.sp),
              Text(
                order.statusKey.tr,
                style: context.font10.copyWith(color: order.statusColor, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
