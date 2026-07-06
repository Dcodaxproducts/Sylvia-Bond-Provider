import 'package:sylvia_bond_provider/imports.dart';

class AuthBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AuthBackButton({this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      key: const ValueKey<String>('auth_back_button'),
      style: IconButton.styleFrom(
        fixedSize: Size(36.sp, 36.sp),
        minimumSize: Size(36.sp, 36.sp),
        padding: EdgeInsets.zero,
        side: BorderSide(color: context.theme.dividerColor),
        shape: AppRadius.r8Shape,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onPressed ?? AppNav.back,
      icon: Icon(Iconsax.arrow_left_2, size: 18.sp),
    );
  }
}
