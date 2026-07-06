import 'package:sylvia_bond_provider/features/payouts/presentation/widgets/forms/payout_result_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutResultScreen extends StatelessWidget {
  const PayoutResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('payout_result_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppPadding.p24,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.sp),
              child: const PayoutResultCard(),
            ),
          ),
        ),
      ),
    );
  }
}
