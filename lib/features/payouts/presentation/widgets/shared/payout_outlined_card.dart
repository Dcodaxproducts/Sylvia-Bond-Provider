import 'package:sylvia_bond_provider/imports.dart';

class PayoutOutlinedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;

  const PayoutOutlinedCard({
    required this.child,
    this.padding = const EdgeInsets.all(0),
    this.backgroundColor,
    this.borderColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: borderColor ?? context.theme.dividerColor),
      ),
      child: child,
    );
  }
}
