import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/controller/payouts_controller.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/methods/payout_method_actions_panel.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/methods/payout_method_detail_card.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/methods/payout_method_metadata_form.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutMethodDetailScreen extends StatefulWidget {
  final String methodId;

  const PayoutMethodDetailScreen({required this.methodId, super.key});

  @override
  State<PayoutMethodDetailScreen> createState() => _PayoutMethodDetailScreenState();
}

class _PayoutMethodDetailScreenState extends State<PayoutMethodDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await PayoutsController.find.loadPayoutMethodDetail(widget.methodId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PayoutsController>(
      builder: (PayoutsController controller) {
        final PayoutMethodModel method =
            controller.payoutMethodDetail ?? controller.payoutMethodById(widget.methodId);
        return PayoutRouteScaffold(
          screenKey: const ValueKey<String>('payout_method_detail_screen'),
          titleKey: 'payout_method_details',
          children: <Widget>[
            PayoutMethodDetailCard(method: method),
            SizedBox(height: 16.sp),
            PayoutMethodMetadataForm(method: method),
            SizedBox(height: 16.sp),
            PayoutMethodActionsPanel(method: method),
          ],
        );
      },
    );
  }
}
