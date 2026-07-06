import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/features/refunds/presentation/widgets/summary/refund_summary_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundSummaryGrid extends StatelessWidget {
  final RefundSummaryModel summary;

  const RefundSummaryGrid({required this.summary, super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12.sp,
      crossAxisSpacing: 12.sp,
      childAspectRatio: 1.9,
      children: <Widget>[
        RefundSummaryCard(
          titleKey: 'refund_requests_total',
          value: summary.totalRequests.toString(),
          color: AppColors.primary,
        ),
        RefundSummaryCard(
          titleKey: 'requested',
          value: summary.requestedRequests.toString(),
          color: const Color(0xFFD97706),
        ),
        RefundSummaryCard(
          titleKey: 'approved',
          value: summary.approvedRequests.toString(),
          color: const Color(0xFF047857),
        ),
        RefundSummaryCard(
          titleKey: 'requested_amount',
          value: summary.totalRequestedAmountText,
          color: const Color(0xFF2563EB),
        ),
      ],
    );
  }
}
