import 'package:sylvia_bond_provider/imports.dart';

class SignupProgress extends StatelessWidget {
  final int currentStep;
  final String titleKey;

  const SignupProgress({required this.currentStep, required this.titleKey, super.key});

  @override
  Widget build(BuildContext context) {
    final double progress = currentStep / 3;

    return Column(
      key: const ValueKey<String>('signup_progress'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(titleKey.tr, style: context.font14.copyWith(fontWeight: FontWeight.w700)),
            ),
            Text(
              'provider_signup_step_$currentStep'.tr,
              style: context.font14.copyWith(color: context.theme.primaryColor),
            ),
          ],
        ),
        SizedBox(height: 12.sp),
        ClipRRect(
          borderRadius: AppRadius.r100,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double value, Widget? child) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 6.sp,
                backgroundColor: context.theme.dividerColor.withValues(alpha: 0.45),
                valueColor: AlwaysStoppedAnimation<Color>(context.theme.primaryColor),
              );
            },
          ),
        ),
      ],
    );
  }
}
