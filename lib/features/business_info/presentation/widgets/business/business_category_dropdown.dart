import 'package:sylvia_bond_provider/features/categories/data/model/models.dart';
import 'package:sylvia_bond_provider/features/categories/presentation/controller/category_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class BusinessCategoryDropdown extends StatefulWidget {
  final ValueNotifier<String> selectedCategoryId;

  const BusinessCategoryDropdown({required this.selectedCategoryId, super.key});

  @override
  State<BusinessCategoryDropdown> createState() => _BusinessCategoryDropdownState();
}

class _BusinessCategoryDropdownState extends State<BusinessCategoryDropdown> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!Get.isRegistered<CategoryController>()) return;
      CategoryController.find.loadBusinessCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<CategoryController>()) {
      return _DisabledBusinessCategoryDropdown(selectedCategoryId: widget.selectedCategoryId);
    }

    return GetBuilder<CategoryController>(
      autoRemove: false,
      builder: (CategoryController controller) {
        return ValueListenableBuilder<String>(
          valueListenable: widget.selectedCategoryId,
          builder: (BuildContext context, String selectedId, Widget? child) {
            final List<BusinessCategoryModel> categories = controller.businessCategories;
            final String? value =
                categories.any((BusinessCategoryModel category) => category.id == selectedId)
                ? selectedId
                : null;

            return DropdownButtonFormField<String>(
              key: const ValueKey<String>('business_category_dropdown'),
              isExpanded: true,
              value: value,
              items: categories
                  .map(
                    (BusinessCategoryModel category) => DropdownMenuItem<String>(
                      value: category.id,
                      child: Text(category.name, style: context.font14),
                    ),
                  )
                  .toList(growable: false),
              onChanged: categories.isEmpty
                  ? null
                  : (String? categoryId) {
                      if (categoryId == null) return;
                      widget.selectedCategoryId.value = categoryId;
                    },
              validator: (String? categoryId) => AppFormValidator.required(
                categoryId ?? widget.selectedCategoryId.value,
                fieldKey: 'business_category',
              ),
              dropdownColor: context.theme.cardColor,
              style: context.font14.copyWith(fontWeight: FontWeight.normal),
              icon: Icon(Iconsax.arrow_down_1, size: 20.sp, color: context.theme.hintColor),
              decoration: InputDecoration(
                labelText: 'business_category'.tr,
                hintText: controller.isLoadingBusinessCategories ? 'loading'.tr : 'select_a_category'.tr,
                prefixIcon: Icon(Iconsax.category, size: 20.sp, color: context.theme.hintColor),
              ),
            );
          },
        );
      },
    );
  }
}

class _DisabledBusinessCategoryDropdown extends StatelessWidget {
  final ValueNotifier<String> selectedCategoryId;

  const _DisabledBusinessCategoryDropdown({required this.selectedCategoryId});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: const ValueKey<String>('business_category_dropdown'),
      isExpanded: true,
      value: null,
      items: const <DropdownMenuItem<String>>[],
      onChanged: null,
      validator: (String? categoryId) =>
          AppFormValidator.required(categoryId ?? selectedCategoryId.value, fieldKey: 'business_category'),
      dropdownColor: context.theme.cardColor,
      style: context.font14.copyWith(fontWeight: FontWeight.normal),
      icon: Icon(Iconsax.arrow_down_1, size: 20.sp, color: context.theme.hintColor),
      decoration: InputDecoration(
        labelText: 'business_category'.tr,
        hintText: 'select_a_category'.tr,
        prefixIcon: Icon(Iconsax.category, size: 20.sp, color: context.theme.hintColor),
      ),
    );
  }
}
