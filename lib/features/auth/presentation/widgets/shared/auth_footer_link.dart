import 'package:flutter/gestures.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AuthFooterLink extends StatelessWidget {
  final String prefixKey;
  final String actionKey;
  final VoidCallback onTap;

  const AuthFooterLink({required this.prefixKey, required this.actionKey, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RichText(
        text: TextSpan(
          style: context.font12.copyWith(color: context.theme.hintColor),
          children: <InlineSpan>[
            TextSpan(text: prefixKey.tr),
            TextSpan(
              text: actionKey.tr,
              style: context.font12.copyWith(color: context.theme.primaryColor, fontWeight: FontWeight.w600),
              recognizer: TapGestureRecognizer()..onTap = onTap,
            ),
          ],
        ),
      ),
    );
  }
}
