import 'package:sylvia_bond_provider/core/widgets/confirmation_dialog.dart';
import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/availability_card.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/item_category_picker.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/item_form_field.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/item_media_upload.dart';
import 'package:sylvia_bond_provider/imports.dart';

enum _EditItemLoadState { loading, ready, failed }

class EditItemScreen extends StatefulWidget {
  final String itemId;

  const EditItemScreen({required this.itemId, super.key});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  late final String _mediaPickerId;
  final GlobalKey<FormState> _editItemFormKey = GlobalKey<FormState>();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemDescriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final ValueNotifier<List<String>> _imageUrls = ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<bool> _isAvailable = ValueNotifier<bool>(true);
  final ValueNotifier<_EditItemLoadState> _loadState = ValueNotifier<_EditItemLoadState>(
    _EditItemLoadState.loading,
  );

  @override
  void initState() {
    super.initState();
    _mediaPickerId = 'items_media_${widget.itemId}';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _itemDescriptionController.dispose();
    _priceController.dispose();
    _imageUrls.dispose();
    _isAvailable.dispose();
    _loadState.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _loadState.value = _EditItemLoadState.loading;
    final ItemsController controller = ItemsController.find;
    await controller.loadGiftCategories();
    final InventoryItemModel? item = await controller.loadItemDetails(widget.itemId);
    if (!mounted) return;
    if (item == null) {
      _loadState.value = _EditItemLoadState.failed;
      return;
    }
    _hydrate(item);
    _loadState.value = _EditItemLoadState.ready;
  }

  void _hydrate(InventoryItemModel item) {
    _itemNameController.text = item.name.isEmpty ? item.titleKey.tr : item.name;
    _itemDescriptionController.text = item.description;
    _priceController.text = item.priceValue <= 0 ? '' : item.priceValue.toStringAsFixed(2);
    _imageUrls.value = item.imageUrls;
    _isAvailable.value = item.availability.isActive;
    ItemsController.find.selectGiftCategoryById(item.categoryId);
  }

  Future<void> _submit() async {
    final bool isValid = _editItemFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusManager.instance.primaryFocus?.unfocus();
    final ItemsController controller = ItemsController.find;
    final bool updated = await controller.updateItem(
      id: widget.itemId,
      request: UpdateItemRequestModel(
        name: _itemNameController.text,
        description: _itemDescriptionController.text,
        price: double.tryParse(_priceController.text.trim()),
        categoryId: controller.selectedGiftCategoryId,
        imageUrls: _imageUrls.value,
        status: _isAvailable.value ? ItemAvailability.active : ItemAvailability.inactive,
        isAvailable: _isAvailable.value,
        reason: _isAvailable.value ? 'Item reactivated by provider.' : 'Item paused by provider.',
      ),
    );
    if (!updated) {
      AppToast.error('item_save_failed');
      return;
    }
    if (mounted) AppNav.back();
  }

  void _confirmDelete() {
    ConfirmationDialog.show(
      title: 'delete_item'.tr,
      subtitle: 'delete_item_subtitle'.tr,
      actionText: 'delete',
      isDestructive: true,
      onAccept: () async {
        final bool deleted = await ItemsController.find.deleteItem(widget.itemId);
        if (!mounted || !deleted) return;
        AppNav.back();
        AppNav.back();
      },
    );
  }

  String? _validatePrice(String? value) {
    final String? requiredMessage = AppFormValidator.required(value, fieldKey: 'price_dollar');
    if (requiredMessage != null) return requiredMessage;
    final double? price = double.tryParse(value!.trim());
    if (price == null || price <= 0) return 'validation_price'.tr;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('edit_item_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(
        titleKey: 'edit_item',
        onBack: AppNav.back,
        backButtonKey: ValueKey<String>('edit_item_back_button'),
      ),
      body: ValueListenableBuilder<_EditItemLoadState>(
        valueListenable: _loadState,
        builder: (BuildContext context, _EditItemLoadState loadState, Widget? child) {
          if (loadState == _EditItemLoadState.loading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('edit_item_shimmer'),
              cardCount: 4,
              showAction: true,
            );
          }
          if (loadState == _EditItemLoadState.failed) {
            return ErrorStateWidget(message: 'item_not_found', onRetry: _load);
          }

          return GetBuilder<ItemsController>(
            autoRemove: false,
            builder: (ItemsController controller) {
              return CustomScrollView(
                key: const ValueKey<String>('edit_item_form_view'),
                slivers: <Widget>[
                  SliverPadding(
                    padding: AppPadding.screen.copyWith(bottom: 24.sp),
                    sliver: SliverToBoxAdapter(
                      child: Form(
                        key: _editItemFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'basic_info'.tr,
                              style: context.font20.copyWith(fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 22.sp),
                            ItemFormField(
                              fieldKey: const ValueKey<String>('item_name_field'),
                              labelKey: 'item_name',
                              hintKey: 'item_name_hint',
                              controller: _itemNameController,
                              validator: (String? value) =>
                                  AppFormValidator.required(value, fieldKey: 'item_name'),
                            ),
                            SizedBox(height: 18.sp),
                            ItemFormField(
                              fieldKey: const ValueKey<String>('item_description_field'),
                              labelKey: 'description',
                              hintKey: 'item_description_hint',
                              controller: _itemDescriptionController,
                              height: 132,
                              maxLines: 4,
                            ),
                            SizedBox(height: 30.sp),
                            Text(
                              'media_upload'.tr,
                              style: context.font20.copyWith(fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 16.sp),
                            ItemMediaUpload(
                              pickerId: _mediaPickerId,
                              onChanged: (List<String> urls) => _imageUrls.value = urls,
                            ),
                            SizedBox(height: 30.sp),
                            Text(
                              'pricing_inventory'.tr,
                              style: context.font20.copyWith(fontWeight: FontWeight.w600),
                            ),
                            SizedBox(height: 22.sp),
                            ItemFormField(
                              fieldKey: const ValueKey<String>('price_dollar_field'),
                              labelKey: 'price_dollar',
                              hintKey: 'price_hint',
                              controller: _priceController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: _validatePrice,
                            ),
                            SizedBox(height: 22.sp),
                            const ItemCategoryPicker(),
                            SizedBox(height: 30.sp),
                            AvailabilityCard(isAvailable: _isAvailable),
                            SizedBox(height: 44.sp),
                            SizedBox(
                              height: 56.sp,
                              width: double.infinity,
                              child: PrimaryButton(
                                text: 'save_changes',
                                isLoading: controller.isSavingItem,
                                onPressed: _submit,
                              ),
                            ),
                            SizedBox(height: 12.sp),
                            SizedBox(
                              height: 52.sp,
                              width: double.infinity,
                              child: PrimaryOutlineButton(text: 'delete_item', onPressed: _confirmDelete),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
