import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OrderStatusBadge extends StatelessWidget {
  final AssignedOrderStatus status;

  const OrderStatusBadge({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
      decoration: BoxDecoration(color: status.backgroundColor, borderRadius: AppRadius.r100),
      child: Text(
        status.labelKey.tr,
        style: context.font12.copyWith(color: status.foregroundColor, fontWeight: FontWeight.w500),
      ),
    );
  }
}
