import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemsFilterTabs extends StatelessWidget {
  const ItemsFilterTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ItemsController>(
      autoRemove: false,
      builder: (ItemsController controller) {
        return AppFilterTabs<String>(
          keyPrefix: 'items_filter',
          items: ItemsController.filters
              .map(
                (String filterKey) =>
                    AppFilterTabItem<String>(value: filterKey, labelKey: filterKey, keyId: filterKey),
              )
              .toList(growable: false),
          selectedValue: controller.selectedFilterKey,
          onChanged: ItemsController.find.selectFilter,
        );
      },
    );
  }
}
