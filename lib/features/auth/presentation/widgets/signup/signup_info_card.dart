import 'package:sylvia_bond_provider/imports.dart';

class SignupInfoCard extends StatelessWidget {
  final String titleKey;
  final String messageKey;

  const SignupInfoCard({required this.titleKey, required this.messageKey, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: AppPadding.p16,
      decoration: ShapeDecoration(
        color: context.theme.primaryColor.withValues(alpha: 0.08),
        shape: AppRadius.r14Shape.copyWith(
          side: BorderSide(color: context.theme.primaryColor.withValues(alpha: 0.18)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Iconsax.info_circle, size: 24.sp, color: context.theme.primaryColor),
          SizedBox(width: 12.sp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titleKey.tr,
                  style: context.font14.copyWith(
                    color: context.theme.primaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.sp),
                Text(messageKey.tr, style: context.font12.copyWith(color: context.theme.hintColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
