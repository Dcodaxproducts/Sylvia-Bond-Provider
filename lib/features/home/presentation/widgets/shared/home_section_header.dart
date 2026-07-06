import 'package:sylvia_bond_provider/imports.dart';

class HomeSectionHeader extends StatelessWidget {
  final String titleKey;
  final String subtitleKey;
  final Widget? trailing;

  const HomeSectionHeader({required this.titleKey, required this.subtitleKey, this.trailing, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(titleKey.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(height: 4.sp),
              Text(subtitleKey.tr, style: context.font12.copyWith(color: context.theme.hintColor)),
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[SizedBox(width: 12.sp), trailing!],
      ],
    );
  }
}
