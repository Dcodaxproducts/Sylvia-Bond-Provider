import 'package:sylvia_bond_provider/imports.dart';

class ChatThreadAvatar extends StatelessWidget {
  final String initials;
  final double size;

  const ChatThreadAvatar({required this.initials, required this.size, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.sp,
      height: size.sp,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.10), shape: BoxShape.circle),
      child: Text(
        initials,
        style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
