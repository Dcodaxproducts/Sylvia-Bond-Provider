import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/earnings_metric_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EarningsSummaryGrid extends StatelessWidget {
  final List<PayoutSummaryMetricModel> metrics;

  const EarningsSummaryGrid({required this.metrics, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: EarningsMetricCard(metric: metrics[0])),
            SizedBox(width: 16.sp),
            Expanded(child: EarningsMetricCard(metric: metrics[1])),
          ],
        ),
        SizedBox(height: 16.sp),
        EarningsMetricCard(metric: metrics[2], wide: true),
      ],
    );
  }
}
