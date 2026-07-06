import 'package:sylvia_bond_provider/imports.dart';

class ItemsHeader extends StatelessWidget {
  final String titleKey;
  final VoidCallback onBack;
  final Key? backButtonKey;

  const ItemsHeader({required this.titleKey, required this.onBack, this.backButtonKey, super.key});

  @override
  Widget build(BuildContext context) {
    return AppRouteHeader(titleKey: titleKey, onBack: onBack, backButtonKey: backButtonKey);
  }
}
