import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/earnings_balance_card.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/earnings/payout_history_tile.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutHistoryScreen extends StatelessWidget {
  const PayoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        return PayoutRouteScaffold(
          screenKey: const ValueKey<String>('payout_history_screen'),
          titleKey: 'payment_history',
          children: controller.isInitialLoading
              ? const <Widget>[
                  InitialLoadingSkeleton(
                    key: ValueKey<String>('payout_history_initial_shimmer'),
                    showFilters: true,
                    cardCount: 4,
                  ),
                ]
              : <Widget>[
                  EarningsBalanceCard(data: controller.data),
                  SizedBox(height: 16.sp),
                  AppFilterTabs<PayoutStatus>(
                    keyPrefix: 'payout_history_filter',
                    items: PayoutStatus.values
                        .map(
                          (PayoutStatus status) => AppFilterTabItem<PayoutStatus>(
                            value: status,
                            labelKey: status.labelKey,
                            keyId: status.name,
                          ),
                        )
                        .toList(growable: false),
                    selectedValue: controller.historyFilter,
                    onChanged: controller.selectHistoryFilter,
                  ),
                  SizedBox(height: 16.sp),
                  for (PayoutHistoryModel payout in controller.visibleHistory) ...<Widget>[
                    PayoutHistoryTile(payout: payout),
                    SizedBox(height: 12.sp),
                  ],
                ],
        );
      },
    );
  }
}
