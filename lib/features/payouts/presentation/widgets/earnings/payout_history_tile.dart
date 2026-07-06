import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutHistoryTile extends StatelessWidget {
  final PayoutHistoryModel payout;

  const PayoutHistoryTile({required this.payout, super.key});

  @override
  Widget build(BuildContext context) {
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
            decoration: BoxDecoration(color: payout.status.backgroundColor, shape: BoxShape.circle),
            child: Icon(payout.status.icon, size: 21.sp, color: payout.status.foregroundColor),
          ),
          SizedBox(width: 14.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  payout.titleKey.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font14.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 3.sp),
                Text(
                  payout.dateKey.tr,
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
              Text(payout.amount, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 5.sp),
              PayoutStatusBadge(status: payout.status),
            ],
          ),
        ],
      ),
    );
  }
}
