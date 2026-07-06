import 'package:sylvia_bond_provider/imports.dart';

class HomeActionRow extends StatelessWidget {
  final VoidCallback onAddItem;
  final VoidCallback onCreateOffer;

  const HomeActionRow({required this.onAddItem, required this.onCreateOffer, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: SizedBox(
            height: 48.sp,
            child: PrimaryOutlineButton(
              onPressed: onAddItem,
              icon: Icon(Iconsax.add_circle, size: 18.sp, color: AppColors.primary),
              text: 'add_item'.tr,
            ),
          ),
        ),
        SizedBox(width: 12.sp),
        Expanded(
          child: SizedBox(
            height: 48.sp,
            child: PrimaryButton(
              onPressed: onCreateOffer,
              icon: Icon(Iconsax.tag, size: 18.sp, color: Colors.white),
              text: 'create_offer',
              color: AppColors.primary,
              textcolor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
