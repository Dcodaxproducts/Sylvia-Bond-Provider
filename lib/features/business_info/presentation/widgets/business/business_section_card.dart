import 'package:sylvia_bond_provider/imports.dart';

class BusinessSectionCard extends StatelessWidget {
  final String titleKey;
  final String? subtitleKey;
  final Widget child;

  const BusinessSectionCard({required this.titleKey, required this.child, this.subtitleKey, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: ShapeDecoration(
        color: context.theme.cardColor,
        shape: AppRadius.r16Shape.copyWith(side: BorderSide(color: context.theme.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(titleKey.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
          if (subtitleKey != null) ...<Widget>[
            SizedBox(height: 4.sp),
            Text(
              subtitleKey!.tr,
              style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
            ),
          ],
          SizedBox(height: 12.sp),
          child,
        ],
      ),
    );
  }
}
