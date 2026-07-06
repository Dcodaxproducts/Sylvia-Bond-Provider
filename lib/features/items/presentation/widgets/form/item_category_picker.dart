import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemCategoryPicker extends StatelessWidget {
  const ItemCategoryPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ItemsController>(
      autoRemove: false,
      builder: (ItemsController controller) {
        final List<ItemCategoryModel> categories = controller.giftCategories;
        final String selectedId = controller.selectedGiftCategoryId;
        final bool selectedExists = categories.any((ItemCategoryModel category) => category.id == selectedId);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('category'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w400)),
            SizedBox(height: 10.sp),
            DropdownButtonFormField<String>(
              key: const ValueKey<String>('item_category_field'),
              value: selectedExists ? selectedId : null,
              isExpanded: true,
              dropdownColor: context.theme.cardColor,
              style: context.font14.copyWith(color: context.theme.colorScheme.onSurface),
              validator: (String? value) => AppFormValidator.required(value, fieldKey: 'category'),
              decoration: InputDecoration(
                hintText: controller.isLoadingGiftCategories ? 'loading'.tr : 'select_item_category'.tr,
                prefixIcon: Icon(Iconsax.category, size: 20.sp, color: context.theme.hintColor),
              ),
              items: categories
                  .map(
                    (ItemCategoryModel category) => DropdownMenuItem<String>(
                      value: category.id,
                      child: Text(category.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(growable: false),
              onChanged: controller.isLoadingGiftCategories
                  ? null
                  : (String? value) {
                      if (value == null) return;
                      final ItemCategoryModel? category = categories.firstWhereOrNull(
                        (ItemCategoryModel item) => item.id == value,
                      );
                      if (category != null) controller.selectGiftCategory(category);
                    },
            ),
          ],
        );
      },
    );
  }
}
