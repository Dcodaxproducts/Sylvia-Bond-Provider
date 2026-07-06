import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_history_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/payout_methods_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/view/request_payout_screen.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/earnings_balance_card.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/earnings_chart_card.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/earnings_summary_grid.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/payout_method_preview_card.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/recent_payouts_section.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        return PayoutRouteScaffold(
          screenKey: const ValueKey<String>('earnings_screen'),
          titleKey: 'earnings',
          children: controller.isInitialLoading
              ? const <Widget>[
                  InitialLoadingSkeleton(
                    key: ValueKey<String>('payouts_initial_shimmer'),
                    showSummaryGrid: true,
                    showAction: true,
                    cardCount: 3,
                  ),
                ]
              : <Widget>[
                  EarningsBalanceCard(
                    data: controller.data,
                    onAddFunds: () => AppNav.push(const RequestPayoutScreen()),
                  ),
                  SizedBox(height: 18.sp),
                  EarningsSummaryGrid(metrics: controller.data.summaryMetrics),
                  SizedBox(height: 16.sp),
                  SizedBox(
                    width: double.infinity,
                    height: 54.sp,
                    child: PrimaryButton(
                      text: 'request_payout',
                      onPressed: () => AppNav.push(const RequestPayoutScreen()),
                    ),
                  ),
                  SizedBox(height: 18.sp),
                  EarningsChartCard(points: controller.data.chartPoints),
                  SizedBox(height: 18.sp),
                  PayoutMethodPreviewCard(
                    method: controller.selectedMethod,
                    onEdit: () => AppNav.push(const PayoutMethodsScreen()),
                  ),
                  SizedBox(height: 18.sp),
                  RecentPayoutsSection(
                    payouts: controller.data.history,
                    onViewAll: () => AppNav.push(const PayoutHistoryScreen()),
                  ),
                ],
        );
      },
    );
  }
}
