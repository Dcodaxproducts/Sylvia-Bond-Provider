import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/imports.dart';

class PayoutStatusBadge extends StatelessWidget {
  final PayoutStatus status;

  const PayoutStatusBadge({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
      decoration: BoxDecoration(color: status.backgroundColor, borderRadius: AppRadius.r100),
      child: Text(
        status.labelKey.tr,
        style: context.font10.copyWith(color: status.foregroundColor, fontWeight: FontWeight.w500),
      ),
    );
  }
}
