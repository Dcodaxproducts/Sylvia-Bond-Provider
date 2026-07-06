import 'package:sylvia_bond_provider/features/refunds/data/enum/refund_status.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundStatusBadge extends StatelessWidget {
  final RefundStatus status;

  const RefundStatusBadge({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
      decoration: BoxDecoration(color: status.backgroundColor, borderRadius: AppRadius.r100),
      child: Text(
        status.labelKey.tr,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.font10.copyWith(color: status.foregroundColor, fontWeight: FontWeight.w500),
      ),
    );
  }
}
