import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/forms/add_payout_method_form.dart';
import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/shared/payout_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AddPayoutMethodScreen extends StatelessWidget {
  const AddPayoutMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PayoutRouteScaffold(
      screenKey: ValueKey<String>('add_payout_method_screen'),
      titleKey: 'payment_method',
      children: <Widget>[AddPayoutMethodForm()],
    );
  }
}
