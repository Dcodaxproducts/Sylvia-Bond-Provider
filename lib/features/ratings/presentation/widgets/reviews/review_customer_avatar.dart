import 'package:sylvia_bond_provider/imports.dart';

class ReviewCustomerAvatar extends StatelessWidget {
  final String initials;
  final double radius;

  const ReviewCustomerAvatar({required this.initials, this.radius = 18, super.key});

  @override
  Widget build(BuildContext context) {
    final double size = radius.sp * 2;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.10), shape: BoxShape.circle),
      child: Text(
        initials,
        style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
