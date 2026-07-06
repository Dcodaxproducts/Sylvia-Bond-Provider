import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_discount_type.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/controller/offers_controller.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/form/offer_activation_card.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/form/offer_date_fields.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/form/offer_discount_type_selector.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/form/offer_item_picker.dart';
import 'package:sylvia_bond_provider/imports.dart';

enum _EditOfferLoadState { loading, ready, failed }

class EditOfferScreen extends StatefulWidget {
  final String offerId;

  const EditOfferScreen({required this.offerId, super.key});

  @override
  State<EditOfferScreen> createState() => _EditOfferScreenState();
}

class _EditOfferScreenState extends State<EditOfferScreen> {
  final GlobalKey<FormState> _editOfferFormKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _rulesController = TextEditingController();
  final ValueNotifier<InventoryItemModel?> _selectedItem = ValueNotifier<InventoryItemModel?>(null);
  final ValueNotifier<DateTime?> _startDate = ValueNotifier<DateTime?>(null);
  final ValueNotifier<DateTime?> _endDate = ValueNotifier<DateTime?>(null);
  final ValueNotifier<OfferDiscountType> _discountType = ValueNotifier<OfferDiscountType>(
    OfferDiscountType.percentage,
  );
  final ValueNotifier<bool> _isActive = ValueNotifier<bool>(true);
  final ValueNotifier<bool> _isSubmitting = ValueNotifier<bool>(false);
  final ValueNotifier<_EditOfferLoadState> _loadState = ValueNotifier<_EditOfferLoadState>(
    _EditOfferLoadState.loading,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _valueController.dispose();
    _rulesController.dispose();
    _selectedItem.dispose();
    _startDate.dispose();
    _endDate.dispose();
    _discountType.dispose();
    _isActive.dispose();
    _isSubmitting.dispose();
    _loadState.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _loadState.value = _EditOfferLoadState.loading;
    final OfferModel? offer = await OffersController.find.loadOfferDetails(widget.offerId);
    if (!mounted) return;
    if (offer == null) {
      _loadState.value = _EditOfferLoadState.failed;
      return;
    }
    _hydrate(offer);
    _loadState.value = _EditOfferLoadState.ready;
  }

  void _hydrate(OfferModel offer) {
    _titleController.text = offer.titleKey.tr;
    _valueController.text = _formatDiscountValue(offer.discountValue);
    _rulesController.text = offer.eligibilityRules;
    _selectedItem.value = _itemFromOffer(offer);
    _startDate.value = offer.startDate;
    _endDate.value = offer.endDate;
    _discountType.value = offer.discountType ?? OfferDiscountType.percentage;
    _isActive.value = offer.isActive ?? offer.status.isActive;
  }

  InventoryItemModel? _itemFromOffer(OfferModel offer) {
    final String? itemId = offer.itemId;
    if (itemId == null) return null;

    final String itemTitle = offer.itemName.trim().isEmpty ? offer.titleKey.tr : offer.itemName;
    return InventoryItemModel(
      id: itemId,
      titleKey: itemTitle,
      name: itemTitle,
      price: '',
      stockKey: '',
      imageAsset: Images.giftIcon,
      imageUrl: offer.imageUrl,
      imageUrls: offer.imageUrl == null ? const <String>[] : <String>[offer.imageUrl!],
      accentColor: AppColors.primary,
      availability: ItemAvailability.active,
      isAvailable: true,
    );
  }

  Future<void> _submit() async {
    final bool isValid = _editOfferFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final InventoryItemModel? selectedItem = _selectedItem.value;
    final DateTime? startDate = _startDate.value;
    if (selectedItem == null || startDate == null || _isSubmitting.value) return;

    FocusManager.instance.primaryFocus?.unfocus();
    _isSubmitting.value = true;
    final OfferModel? updatedOffer = await OffersController.find.updateOffer(
      id: widget.offerId,
      request: OfferRequestModel(
        itemId: selectedItem.id,
        title: _titleController.text.trim(),
        discountType: _discountType.value,
        discountValue: double.tryParse(_valueController.text.trim()),
        startDate: _apiDate(startDate),
        endDate: _endDate.value == null ? null : _apiDate(_endDate.value!),
        eligibilityRules: _rulesController.text.trim(),
        isActive: _isActive.value,
      ),
    );
    _isSubmitting.value = false;

    if (updatedOffer == null) {
      AppToast.error('offer_save_failed');
      return;
    }
    if (mounted) AppNav.back(result: true);
  }

  String? _validateDiscountValue(String? value) {
    final String? requiredMessage = AppFormValidator.required(value, fieldKey: 'value');
    if (requiredMessage != null) return requiredMessage;
    final double? parsedValue = double.tryParse(value!.trim());
    if (parsedValue == null || parsedValue <= 0) return 'validation_price'.tr;
    return null;
  }

  String _formatDiscountValue(double? value) {
    if (value == null || value <= 0) return '';
    if (value % 1 == 0) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  String _apiDate(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day).toIso8601String();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey<String>('edit_offer_screen'),
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: const AppRouteAppBar(
        titleKey: 'edit_offer',
        onBack: AppNav.back,
        backButtonKey: ValueKey<String>('edit_offer_back_button'),
      ),
      body: ValueListenableBuilder<_EditOfferLoadState>(
        valueListenable: _loadState,
        builder: (BuildContext context, _EditOfferLoadState loadState, Widget? child) {
          if (loadState == _EditOfferLoadState.loading) {
            return const ScreenInitialShimmer(
              key: ValueKey<String>('edit_offer_shimmer'),
              cardCount: 4,
              showAction: true,
            );
          }
          if (loadState == _EditOfferLoadState.failed) {
            return ErrorStateWidget(message: 'offer_not_found', onRetry: _load);
          }

          return CustomScrollView(
            key: const ValueKey<String>('edit_offer_form_view'),
            slivers: <Widget>[
              SliverPadding(
                padding: AppPadding.screen.copyWith(bottom: 24.sp),
                sliver: SliverToBoxAdapter(
                  child: Form(
                    key: _editOfferFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'item_selection'.tr,
                          style: context.font18.copyWith(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 14.sp),
                        OfferItemPicker(selectedItem: _selectedItem),
                        SizedBox(height: 28.sp),
                        Text(
                          'discount_details'.tr,
                          style: context.font18.copyWith(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 14.sp),
                        Text('title'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 8.sp),
                        SizedBox(
                          height: 56.sp,
                          child: CustomTextField(
                            fieldKey: const ValueKey<String>('offer_title_field'),
                            controller: _titleController,
                            hintText: 'offer_title_hint'.tr,
                            prefixIcon: Iconsax.edit_2,
                            validator: (String? value) => AppFormValidator.required(value, fieldKey: 'title'),
                          ),
                        ),
                        SizedBox(height: 20.sp),
                        OfferDiscountTypeSelector(selectedType: _discountType),
                        SizedBox(height: 20.sp),
                        Text('value'.tr, style: context.font14.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 8.sp),
                        SizedBox(
                          height: 56.sp,
                          child: CustomTextField(
                            fieldKey: const ValueKey<String>('offer_value_field'),
                            controller: _valueController,
                            hintText: 'discount_value_hint'.tr,
                            suffixIcon: Iconsax.percentage_square,
                            suffixIconButton: false,
                            keyboardType: TextInputType.number,
                            validator: _validateDiscountValue,
                          ),
                        ),
                        SizedBox(height: 28.sp),
                        Text('duration'.tr, style: context.font18.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 16.sp),
                        OfferDateFields(startDate: _startDate, endDate: _endDate),
                        SizedBox(height: 24.sp),
                        Text(
                          'eligibility_rules'.tr,
                          style: context.font14.copyWith(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 8.sp),
                        SizedBox(
                          height: 82.sp,
                          child: CustomTextField(
                            controller: _rulesController,
                            hintText: 'eligibility_rules_hint'.tr,
                            maxLines: 3,
                          ),
                        ),
                        SizedBox(height: 24.sp),
                        OfferActivationCard(isActive: _isActive),
                        SizedBox(height: 44.sp),
                        SizedBox(
                          width: double.infinity,
                          height: 56.sp,
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _isSubmitting,
                            builder: (BuildContext context, bool isSubmitting, Widget? child) {
                              return PrimaryButton(
                                text: 'save_changes',
                                isLoading: isSubmitting,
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
          );
        },
      ),
    );
  }
}
