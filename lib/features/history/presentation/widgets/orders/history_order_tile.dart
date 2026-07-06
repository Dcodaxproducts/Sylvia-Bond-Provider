import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class HistoryOrderTile extends StatelessWidget {
  final HistoryOrderModel order;

  const HistoryOrderTile({required this.order, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r12,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 45.sp,
            height: 45.sp,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: AppRadius.r12,
            ),
            child: Icon(order.icon, color: AppColors.primary, size: 22.sp),
          ),
          SizedBox(width: 14.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  order.idKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font14.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 4.sp),
                Text(
                  order.metaKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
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
                order.status.labelKey.tr,
                style: context.font10.copyWith(
                  color: order.status.foregroundColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
