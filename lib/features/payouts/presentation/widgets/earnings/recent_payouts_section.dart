import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/payout_history_tile.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RecentPayoutsSection extends StatelessWidget {
  final List<PayoutHistoryModel> payouts;
  final VoidCallback onViewAll;

  const RecentPayoutsSection({required this.payouts, required this.onViewAll, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text('recent_payouts'.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
            ),
            TextButton(
              onPressed: onViewAll,
              child: Text(
                'view_all'.tr,
                style: context.font14.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.sp),
        for (PayoutHistoryModel payout in payouts.take(3)) ...<Widget>[
          PayoutHistoryTile(payout: payout),
          SizedBox(height: 12.sp),
        ],
      ],
    );
  }
}
