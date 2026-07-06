import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/presentation/controller/items_controller.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/availability_card.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/item_category_picker.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/item_form_field.dart';
import 'package:sylvia_bond_provider/features/items/presentation/widgets/form/item_media_upload.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final GlobalKey<FormState> _addItemFormKey = GlobalKey<FormState>();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemDescriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final ValueNotifier<List<String>> _imageUrls = ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<bool> _isAvailable = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ItemsController.find.loadGiftCategories();
    });
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _itemDescriptionController.dispose();
    _priceController.dispose();
    _imageUrls.dispose();
    _isAvailable.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final bool isValid = _addItemFormKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final ItemsController controller = ItemsController.find;
    final double price = double.tryParse(_priceController.text.trim()) ?? 0;
    final bool created = await controller.createItem(
      request: CreateItemRequestModel(
        name: _itemNameController.text,
        description: _itemDescriptionController.text,
        price: price,
        categoryId: controller.selectedGiftCategoryId,
        imageUrls: _imageUrls.value,
      ),
    );
    if (!created) {
      AppToast.error('item_save_failed');
      return;
    }
    if (!_isAvailable.value && controller.selectedItem != null) {
      await controller.updateItemAvailability(controller.selectedItem!.id, false);
    }
    if (mounted) AppNav.back();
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
      key: const ValueKey<String>('add_item_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(
        titleKey: 'add_new_item',
        onBack: AppNav.back,
        backButtonKey: ValueKey<String>('items_form_back_button'),
      ),
      body: CustomScrollView(
        key: const ValueKey<String>('items_form_view'),
        slivers: <Widget>[
          SliverPadding(
            padding: AppPadding.screen.copyWith(bottom: 24.sp),
            sliver: SliverToBoxAdapter(
              child: Form(
                key: _addItemFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('basic_info'.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 22.sp),
                    ItemFormField(
                      fieldKey: const ValueKey<String>('item_name_field'),
                      labelKey: 'item_name',
                      hintKey: 'item_name_hint',
                      controller: _itemNameController,
                      validator: (String? value) => AppFormValidator.required(value, fieldKey: 'item_name'),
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
                    Text('media_upload'.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 16.sp),
                    ItemMediaUpload(onChanged: (List<String> urls) => _imageUrls.value = urls),
                    SizedBox(height: 30.sp),
                    Text('pricing_inventory'.tr, style: context.font20.copyWith(fontWeight: FontWeight.w600)),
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
                      child: GetBuilder<ItemsController>(
                        autoRemove: false,
                        builder: (ItemsController controller) {
                          return PrimaryButton(
                            text: 'save_changes',
                            isLoading: controller.isSavingItem,
                            onPressed: _submit,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
