import 'package:sylvia_bond_provider/imports.dart';

class PrimaryFAB extends StatelessWidget {
  final VoidCallback onPressed;
  final Key? buttonKey;
  final IconData icon;

  const PrimaryFAB({super.key, required this.onPressed, this.buttonKey, this.icon = Iconsax.add_circle});

  @override
  Widget build(BuildContext context) {
    final Widget fab = FloatingActionButton(
      key: buttonKey,
      heroTag: null,
      onPressed: onPressed,
      backgroundColor: AppColors.primary,
      elevation: 4,
      shape: const CircleBorder(),
      child: Icon(icon, size: 28.sp, color: Colors.white),
    );

    return fab;
  }
}
