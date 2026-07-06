import 'package:sylvia_bond_provider/features/categories/data/model/models.dart';
import 'package:sylvia_bond_provider/features/categories/presentation/controller/category_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class SignupCategoryDropdown extends StatelessWidget {
  const SignupCategoryDropdown({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryController>(
      builder: (CategoryController controller) {
        final List<BusinessCategoryModel> categories = controller.businessCategories;
        final String? selectedId =
            categories.any(
              (BusinessCategoryModel category) => category.id == controller.selectedBusinessCategoryId,
            )
            ? controller.selectedBusinessCategoryId
            : null;

        return Padding(
          padding: EdgeInsetsDirectional.only(top: 12.sp),
          child: DropdownButtonFormField<String>(
            value: selectedId,
            items: categories
                .map(
                  (BusinessCategoryModel category) => DropdownMenuItem<String>(
                    value: category.id,
                    child: Text(category.name, style: context.font14),
                  ),
                )
                .toList(),
            onChanged: categories.isEmpty
                ? null
                : (String? value) {
                    final BusinessCategoryModel category = categories.firstWhere(
                      (BusinessCategoryModel item) => item.id == value,
                    );
                    controller.selectBusinessCategory(category);
                  },
            validator: (String? value) => AppFormValidator.required(value, fieldKey: 'business_category'),
            dropdownColor: context.theme.cardColor,
            style: context.font14.copyWith(fontWeight: FontWeight.normal),
            icon: Icon(Iconsax.arrow_down_1, size: 20.sp, color: context.theme.hintColor),
            decoration: InputDecoration(
              labelText: 'business_category'.tr,
              hintText: 'select_a_category'.tr,
              prefixIcon: Icon(Iconsax.category, size: 20.sp, color: context.theme.hintColor),
            ),
          ),
        );
      },
    );
  }
}
