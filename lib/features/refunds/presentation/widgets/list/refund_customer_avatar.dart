import 'package:sylvia_bond_provider/features/refunds/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RefundCustomerAvatar extends StatelessWidget {
  final RefundCustomerModel customer;

  const RefundCustomerAvatar({required this.customer, super.key});

  @override
  Widget build(BuildContext context) {
    if (customer.avatarUrl.isNotEmpty) {
      return AppImage(url: customer.avatarUrl, width: 48.sp, height: 48.sp, borderRadius: AppRadius.r16);
    }

    final String trimmedName = customer.name.trim();
    final String initial = trimmedName.isEmpty ? '?' : trimmedName.substring(0, 1).toUpperCase();
    return Container(
      width: 48.sp,
      height: 48.sp,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: AppRadius.r16,
      ),
      child: Text(
        initial,
        style: context.font18.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
