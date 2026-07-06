import 'package:sylvia_bond_provider/features/offers/data/enum/offer_filter.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OffersFilterTabs extends StatelessWidget {
  const OffersFilterTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OffersController>(
      builder: (OffersController controller) {
        return AppFilterTabs<OfferFilter>(
          keyPrefix: 'offers_filter',
          items: OfferFilter.values
              .map(
                (OfferFilter filter) => AppFilterTabItem<OfferFilter>(
                  value: filter,
                  labelKey: filter.labelKey,
                  keyId: filter.labelKey,
                ),
              )
              .toList(growable: false),
          selectedValue: controller.selectedFilter,
          onChanged: OffersController.find.selectFilter,
        );
      },
    );
  }
}
