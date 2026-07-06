import 'package:sylvia_bond_provider/imports.dart';

class CreateOfferButton extends StatelessWidget {
  final VoidCallback onPressed;

  const CreateOfferButton({required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey<String>('create_offer_button'),
      width: double.infinity,
      height: 56.sp,
      child: PrimaryButton(
        text: 'create_new_offer',
        icon: Icon(Iconsax.add_circle, color: context.theme.colorScheme.onPrimary, size: 20.sp),
        onPressed: onPressed,
      ),
    );
  }
}
