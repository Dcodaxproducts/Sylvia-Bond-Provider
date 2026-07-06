import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OfferItemPicker extends StatefulWidget {
  final ValueNotifier<InventoryItemModel?> selectedItem;

  const OfferItemPicker({required this.selectedItem, super.key});

  @override
  State<OfferItemPicker> createState() => _OfferItemPickerState();
}

class _OfferItemPickerState extends State<OfferItemPicker> {
  final TextEditingController _searchController = TextEditingController();
  final ValueNotifier<String> _query = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ItemsController.find.loadLookupItems();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _query.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final String query = _searchController.text;
    if (_query.value != query) _query.value = query;
  }

  List<InventoryItemModel> _filterItems(List<InventoryItemModel> items, String query) {
    final String normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return items;

    return items
        .where((InventoryItemModel item) {
          final String title = _titleFor(item).toLowerCase();
          final String category = item.categoryName.toLowerCase();
          final String price = item.price.toLowerCase();
          return title.contains(normalizedQuery) ||
              category.contains(normalizedQuery) ||
              price.contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  String _titleFor(InventoryItemModel item) {
    if (item.name.trim().isNotEmpty) return item.name.trim();
    return item.titleKey.tr;
  }

  String _assetFor(InventoryItemModel item) {
    return item.imageAsset.trim().isEmpty ? Images.giftIcon : item.imageAsset;
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      validator: (String? value) {
        return AppFormValidator.required(widget.selectedItem.value?.id, fieldKey: 'item_selection');
      },
      builder: (FormFieldState<String> fieldState) {
        return Container(
          key: const ValueKey<String>('offer_item_picker'),
          padding: AppPadding.p16,
          decoration: BoxDecoration(
            color: context.theme.cardColor,
            borderRadius: AppRadius.r16,
            border: Border.all(
              color: fieldState.hasError ? context.theme.colorScheme.error : context.theme.dividerColor,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CustomTextField(
                fieldKey: const ValueKey<String>('offer_item_search_field'),
                controller: _searchController,
                hintText: 'search_items_hint'.tr,
                prefixIcon: Iconsax.search_normal,
              ),
              SizedBox(height: 12.sp),
              GetBuilder<ItemsController>(
                builder: (ItemsController controller) {
                  if (controller.isLoadingLookupItems && controller.lookupItems.isEmpty) {
                    return SizedBox(
                      height: 74.sp,
                      child: const Center(child: Loading()),
                    );
                  }

                  return ValueListenableBuilder<String>(
                    valueListenable: _query,
                    builder: (BuildContext context, String query, Widget? child) {
                      final List<InventoryItemModel> items = _filterItems(controller.lookupItems, query);
                      if (items.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 14.sp),
                          child: Text(
                            'no_items_found'.tr,
                            style: context.font12.copyWith(color: context.theme.hintColor),
                          ),
                        );
                      }

                      return ValueListenableBuilder<InventoryItemModel?>(
                        valueListenable: widget.selectedItem,
                        builder: (BuildContext context, InventoryItemModel? selectedItem, Widget? child) {
                          return Column(
                            children: <Widget>[
                              for (final InventoryItemModel item in items.take(4)) ...<Widget>[
                                _OfferItemOption(
                                  item: item,
                                  title: _titleFor(item),
                                  asset: _assetFor(item),
                                  selected: selectedItem?.id == item.id,
                                  onTap: () {
                                    widget.selectedItem.value = item;
                                    fieldState.didChange(item.id);
                                  },
                                ),
                                if (item.id != items.take(4).last.id)
                                  Divider(height: 16.sp, color: context.theme.dividerColor),
                              ],
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),
              if (fieldState.hasError) ...<Widget>[
                SizedBox(height: 8.sp),
                Text(
                  fieldState.errorText!,
                  style: context.font12.copyWith(color: context.theme.colorScheme.error),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OfferItemOption extends StatelessWidget {
  final InventoryItemModel item;
  final String title;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  const _OfferItemOption({
    required this.item,
    required this.title,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey<String>('offer_item_option_${item.id}'),
      borderRadius: AppRadius.r14,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.sp),
        child: Row(
          children: <Widget>[
            Container(
              width: 48.sp,
              height: 48.sp,
              padding: AppPadding.p8,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: AppRadius.r14,
              ),
              child: AppImage(
                url: item.imageUrl,
                asset: item.imageUrl == null ? asset : null,
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 12.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.font14.copyWith(fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 3.sp),
                  Text(
                    item.price,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.font12.copyWith(color: context.theme.hintColor),
                  ),
                ],
              ),
            ),
            SizedBox(width: 10.sp),
            Icon(
              selected ? Iconsax.tick_circle : Iconsax.arrow_right_3,
              size: 20.sp,
              color: selected ? AppColors.primary : context.theme.hintColor,
            ),
          ],
        ),
      ),
    );
  }
}
