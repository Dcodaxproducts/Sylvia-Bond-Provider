import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_outlined_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EarningsMetricCard extends StatelessWidget {
  final PayoutSummaryMetricModel metric;
  final bool wide;

  const EarningsMetricCard({required this.metric, this.wide = false, super.key});

  @override
  Widget build(BuildContext context) {
    return PayoutOutlinedCard(
      padding: AppPadding.p16,
      child: SizedBox(
        height: wide ? 90.sp : 86.sp,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              metric.titleKey.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font14.copyWith(
                color: context.theme.textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w400,
              ),
            ),
            const Spacer(),
            Text(
              metric.amount,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font24.copyWith(
                color: metric.highlightAmount ? AppColors.primary : context.theme.textTheme.bodyMedium?.color,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.sp),
            Text(
              metric.subtitleKey.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}
