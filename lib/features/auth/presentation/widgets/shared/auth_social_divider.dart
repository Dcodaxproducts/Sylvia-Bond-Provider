import 'package:sylvia_bond_provider/imports.dart';

class AuthSocialDivider extends StatelessWidget {
  const AuthSocialDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Divider(color: context.theme.dividerColor, thickness: 1.sp),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.sp),
          child: Text(
            'provider_social_divider'.tr,
            style: context.font12.copyWith(color: context.theme.hintColor),
          ),
        ),
        Expanded(
          child: Divider(color: context.theme.dividerColor, thickness: 1.sp),
        ),
      ],
    );
  }
}
