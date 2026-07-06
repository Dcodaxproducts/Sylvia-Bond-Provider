import 'package:sylvia_bond_provider/imports.dart';

class SocialLogin extends StatelessWidget {
  const SocialLogin({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        IconButton.outlined(
          style: IconButton.styleFrom(
            backgroundColor: context.theme.dividerColor.withValues(alpha: 0.5),
            side: BorderSide.none,
          ),
          onPressed: _showUnavailable,
          icon: Image.asset(Images.facebookIcon, width: 26.sp, height: 26.sp),
        ),
        SizedBox(width: 14.sp),
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor: context.theme.dividerColor.withValues(alpha: 0.5),
            side: BorderSide.none,
          ),
          onPressed: _showUnavailable,
          icon: Image.asset(Images.googleIcon, width: 26.sp, height: 26.sp),
        ),
        SizedBox(width: 14.sp),
        IconButton(
          style: IconButton.styleFrom(
            backgroundColor: context.theme.dividerColor.withValues(alpha: 0.5),
            side: BorderSide.none,
          ),
          onPressed: _showUnavailable,
          icon: Image.asset(Images.appleIcon, width: 26.sp, height: 26.sp),
        ),
      ],
    );
  }

  void _showUnavailable() => AppToast.info('social_login_unavailable');
}
