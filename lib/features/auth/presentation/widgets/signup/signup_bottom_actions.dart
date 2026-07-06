import 'package:sylvia_bond_provider/features/auth/presentation/widgets/shared/auth_footer_link.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupBottomActions extends StatelessWidget {
  final int step;
  final VoidCallback onPrimary;
  final VoidCallback onSignIn;
  final bool isLoading;

  const SignupBottomActions({
    required this.step,
    required this.onPrimary,
    required this.onSignIn,
    this.isLoading = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        PrimaryButton(text: _buttonKey, isLoading: isLoading, onPressed: onPrimary),
        if (step == 1) ...<Widget>[
          SizedBox(height: 24.sp),
          AuthFooterLink(prefixKey: 'already_have_account', actionKey: 'sign_in_here', onTap: onSignIn),
        ],
        SizedBox(height: step == 1 ? 8.sp : 22.sp),
        if (step == 3)
          Text(
            'provider_signup_step_3_footer'.tr,
            textAlign: TextAlign.center,
            style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w600),
          ),
      ],
    );
  }

  String get _buttonKey {
    return switch (step) {
      1 => 'continue_to_step_2',
      2 => 'continue',
      _ => 'create_account',
    };
  }
}
