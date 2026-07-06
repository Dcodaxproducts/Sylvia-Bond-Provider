import 'package:sylvia_bond_provider/imports.dart';

class FulfillmentOptionCard extends StatelessWidget {
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const FulfillmentOptionCard({
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final Color borderColor = selected ? context.theme.primaryColor : context.theme.dividerColor;
    final Color backgroundColor = selected
        ? context.theme.primaryColor.withValues(alpha: 0.06)
        : context.theme.cardColor;

    return InkWell(
      key: ValueKey<String>('fulfillment_$titleKey'),
      onTap: onTap,
      borderRadius: AppRadius.r16,
      child: Container(
        width: double.infinity,
        padding: AppPadding.p16,
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: AppRadius.r16Shape.copyWith(
            side: BorderSide(color: borderColor, width: selected ? 1.4.sp : 1.sp),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              icon,
              size: 22.sp,
              color: selected ? context.theme.primaryColor : context.theme.colorScheme.secondary,
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(titleKey.tr, style: context.font16.copyWith(fontWeight: FontWeight.w700)),
                  SizedBox(height: 8.sp),
                  Text(subtitleKey.tr, style: context.font14.copyWith(color: context.theme.hintColor)),
                ],
              ),
            ),
            if (selected) Icon(Iconsax.tick_circle, size: 22.sp, color: context.theme.primaryColor),
          ],
        ),
      ),
    );
  }
}
