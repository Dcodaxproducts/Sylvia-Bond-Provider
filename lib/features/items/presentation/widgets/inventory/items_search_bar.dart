import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ItemsSearchBar extends StatefulWidget {
  const ItemsSearchBar({super.key});

  @override
  State<ItemsSearchBar> createState() => _ItemsSearchBarState();
}

class _ItemsSearchBarState extends State<ItemsSearchBar> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters(ItemsController controller) {
    _searchController.clear();
    controller.resetInventoryFilters();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ItemsController>(
      autoRemove: false,
      builder: (ItemsController controller) {
        return SizedBox(
          height: 56.sp,
          child: TextFormField(
            key: const ValueKey<String>('items_search_field'),
            controller: _searchController,
            onChanged: controller.updateSearchQuery,
            textInputAction: TextInputAction.search,
            onTapOutside: (PointerDownEvent event) => FocusScope.of(context).unfocus(),
            style: context.font14.copyWith(fontWeight: FontWeight.w400),
            decoration: InputDecoration(
              hintText: 'search_items_hint'.tr,
              prefixIcon: Icon(Iconsax.search_normal_1, color: context.theme.hintColor, size: 22.sp),
              suffixIcon: Padding(
                padding: EdgeInsets.all(5.sp),
                child: IconButton(
                  key: const ValueKey<String>('items_filter_button'),
                  onPressed: () => _resetFilters(controller),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: AppRadius.r14Shape,
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(Iconsax.setting_4, size: 22.sp),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
