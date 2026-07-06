import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/forms/request_payout_form.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RequestPayoutScreen extends StatelessWidget {
  const RequestPayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        return PayoutRouteScaffold(
          screenKey: const ValueKey<String>('request_payout_screen'),
          titleKey: 'request_payout',
          children: controller.isInitialLoading
              ? const <Widget>[
                  InitialLoadingSkeleton(
                    key: ValueKey<String>('request_payout_initial_shimmer'),
                    cardCount: 3,
                  ),
                ]
              : const <Widget>[RequestPayoutForm()],
        );
      },
    );
  }
}
