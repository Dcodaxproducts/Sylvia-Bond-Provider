import 'package:sylvia_bond_provider/imports.dart';

class RefundSummaryCard extends StatelessWidget {
  final String titleKey;
  final String value;
  final Color color;

  const RefundSummaryCard({required this.titleKey, required this.value, required this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.card,
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: 0.08), context.theme.cardColor),
        borderRadius: AppRadius.r14,
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            titleKey.tr,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 8.sp),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.font18.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
