import 'package:sylvia_bond_provider/features/offers/data/enum/offer_discount_type.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OfferDiscountTypeSelector extends StatelessWidget {
  final ValueNotifier<OfferDiscountType> selectedType;

  const OfferDiscountTypeSelector({required this.selectedType, super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<OfferDiscountType>(
      valueListenable: selectedType,
      builder: (BuildContext context, OfferDiscountType value, Widget? child) {
        return Wrap(
          spacing: 8.sp,
          children: OfferDiscountType.values
              .map(
                (OfferDiscountType type) => ChoiceChip(
                  key: ValueKey<String>('offer_discount_${type.name}'),
                  label: Text(type.labelKey.tr),
                  selected: value == type,
                  showCheckmark: false,
                  onSelected: (bool selected) {
                    if (selected) {
                      selectedType.value = type;
                    }
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: context.theme.cardColor,
                  side: BorderSide(color: value == type ? AppColors.primary : context.theme.dividerColor),
                  labelStyle: context.font12.copyWith(
                    color: value == type ? Colors.white : context.theme.hintColor,
                    fontWeight: FontWeight.w500,
                  ),
                  shape: AppRadius.r8Shape,
                ),
              )
              .toList(growable: false),
        );
      },
    );
  }
}
