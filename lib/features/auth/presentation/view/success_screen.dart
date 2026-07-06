import 'package:sylvia_bond_provider/imports.dart';

class SuccessScreen extends StatelessWidget {
  final String titleKey;
  final String messageKey;
  final String buttonKey;
  final Widget destination;

  const SuccessScreen({
    required this.titleKey,
    required this.messageKey,
    required this.destination,
    required this.buttonKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: AppPadding.screen,
        child: Column(
          children: <Widget>[
            const Spacer(),
            Image.asset(Images.successIcon, width: 170.sp, height: 120.sp),
            SizedBox(height: 30.sp),
            Text(titleKey.tr, style: context.font24.copyWith(fontWeight: FontWeight.w700)),
            SizedBox(height: 8.sp),
            Text(
              messageKey.tr,
              style: context.font14.copyWith(color: context.theme.hintColor),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            PrimaryButton(text: buttonKey, onPressed: () => AppNav.pushReplacement(destination)),
          ],
        ),
      ),
    );
  }
}
