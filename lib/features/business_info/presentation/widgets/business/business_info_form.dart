import 'package:sylvia_bond_provider/features/business_info/data/enum/business_day.dart';
import 'package:sylvia_bond_provider/features/business_info/data/enum/fulfillment_method.dart';
import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/business_category_dropdown.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/business_hours_editor.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/business_section_card.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/fulfillment_methods_selector.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/store_address_fields.dart';
import 'package:sylvia_bond_provider/imports.dart';

class BusinessInfoForm extends StatefulWidget {
  final BusinessInfoModel businessInfo;

  const BusinessInfoForm({required this.businessInfo, super.key});

  @override
  State<BusinessInfoForm> createState() => BusinessInfoFormState();
}

class BusinessInfoFormState extends State<BusinessInfoForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _businessNameController;
  late final TextEditingController _legalNameController;
  late final TextEditingController _taxIdController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _serviceAreaController;
  late final TextEditingController _headquartersController;
  late final TextEditingController _websiteController;
  late final TextEditingController _storeLine1Controller;
  late final TextEditingController _storeCityController;
  late final TextEditingController _storeStateController;
  late final TextEditingController _storeCountryController;
  late final TextEditingController _storePostalCodeController;
  late final Map<BusinessDay, ValueNotifier<bool>> _openStates;
  late final Map<BusinessDay, TextEditingController> _openControllers;
  late final Map<BusinessDay, TextEditingController> _closeControllers;
  late final ValueNotifier<String> _businessCategoryId;
  late final ValueNotifier<Set<FulfillmentMethod>> _fulfillmentMethods;
  late final ValueNotifier<bool> _autoAcceptOrders;

  @override
  void initState() {
    super.initState();
    _businessNameController = TextEditingController();
    _legalNameController = TextEditingController();
    _taxIdController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _serviceAreaController = TextEditingController();
    _headquartersController = TextEditingController();
    _websiteController = TextEditingController();
    _storeLine1Controller = TextEditingController();
    _storeCityController = TextEditingController();
    _storeStateController = TextEditingController();
    _storeCountryController = TextEditingController();
    _storePostalCodeController = TextEditingController();
    _openStates = <BusinessDay, ValueNotifier<bool>>{
      for (final BusinessDay day in BusinessDay.values) day: ValueNotifier<bool>(false),
    };
    _openControllers = <BusinessDay, TextEditingController>{
      for (final BusinessDay day in BusinessDay.values) day: TextEditingController(),
    };
    _closeControllers = <BusinessDay, TextEditingController>{
      for (final BusinessDay day in BusinessDay.values) day: TextEditingController(),
    };
    _businessCategoryId = ValueNotifier<String>('');
    _fulfillmentMethods = ValueNotifier<Set<FulfillmentMethod>>(<FulfillmentMethod>{});
    _autoAcceptOrders = ValueNotifier<bool>(false);
    _hydrate(widget.businessInfo);
  }

  @override
  void didUpdateWidget(covariant BusinessInfoForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.businessInfo != widget.businessInfo) {
      _hydrate(widget.businessInfo);
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _legalNameController.dispose();
    _taxIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _serviceAreaController.dispose();
    _headquartersController.dispose();
    _websiteController.dispose();
    _storeLine1Controller.dispose();
    _storeCityController.dispose();
    _storeStateController.dispose();
    _storeCountryController.dispose();
    _storePostalCodeController.dispose();
    for (final ValueNotifier<bool> notifier in _openStates.values) {
      notifier.dispose();
    }
    for (final TextEditingController controller in _openControllers.values) {
      controller.dispose();
    }
    for (final TextEditingController controller in _closeControllers.values) {
      controller.dispose();
    }
    _businessCategoryId.dispose();
    _fulfillmentMethods.dispose();
    _autoAcceptOrders.dispose();
    super.dispose();
  }

  BusinessInfoRequestModel? buildValidatedRequest() {
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return null;

    FocusManager.instance.primaryFocus?.unfocus();
    return _buildRequest();
  }

  void _hydrate(BusinessInfoModel businessInfo) {
    _businessNameController.text = businessInfo.businessName;
    _legalNameController.text = businessInfo.legalName;
    _taxIdController.text = businessInfo.taxId;
    _emailController.text = businessInfo.email;
    _phoneController.text = businessInfo.phone;
    _serviceAreaController.text = businessInfo.serviceArea;
    _headquartersController.text = businessInfo.headquarters;
    _websiteController.text = businessInfo.website;
    _storeLine1Controller.text = businessInfo.storeAddress.line1.isEmpty
        ? businessInfo.businessAddress
        : businessInfo.storeAddress.line1;
    _storeCityController.text = businessInfo.storeAddress.city;
    _storeStateController.text = businessInfo.storeAddress.state;
    _storeCountryController.text = businessInfo.storeAddress.country;
    _storePostalCodeController.text = businessInfo.storeAddress.postalCode;
    _businessCategoryId.value = businessInfo.businessCategoryId;
    _fulfillmentMethods.value = _parseFulfillmentMethods(businessInfo.fulfillmentMethods);
    _autoAcceptOrders.value = businessInfo.autoAcceptOrders;
    _hydrateBusinessHours(businessInfo.businessHours);
  }

  void _hydrateBusinessHours(List<BusinessHourModel> businessHours) {
    for (final BusinessDay day in BusinessDay.values) {
      final BusinessHourModel? hour = _businessHourFor(day, businessHours);
      _openStates[day]!.value = hour?.isOpen ?? false;
      _openControllers[day]!.text = hour?.openTime ?? '';
      _closeControllers[day]!.text = hour?.closeTime ?? '';
    }
  }

  BusinessHourModel? _businessHourFor(BusinessDay day, List<BusinessHourModel> businessHours) {
    for (final BusinessHourModel hour in businessHours) {
      if (hour.day.toUpperCase() == day.apiValue) return hour;
    }
    return null;
  }

  Set<FulfillmentMethod> _parseFulfillmentMethods(List<String> values) {
    return FulfillmentMethod.values
        .where((FulfillmentMethod method) => values.contains(method.apiValue))
        .toSet();
  }

  BusinessInfoRequestModel _buildRequest() {
    return BusinessInfoRequestModel(
      businessName: _businessNameController.text.trim(),
      legalName: _legalNameController.text.trim(),
      taxId: _taxIdController.text.trim(),
      businessCategoryId: _businessCategoryId.value,
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      businessAddress: _storeLine1Controller.text.trim(),
      serviceArea: _serviceAreaController.text.trim(),
      headquarters: _headquartersController.text.trim(),
      website: _websiteController.text.trim(),
      storeAddress: StoreAddressModel(
        line1: _storeLine1Controller.text.trim(),
        city: _storeCityController.text.trim(),
        state: _storeStateController.text.trim(),
        country: _storeCountryController.text.trim(),
        postalCode: _storePostalCodeController.text.trim(),
      ),
      businessHours: _buildBusinessHours(),
      fulfillmentMethods: FulfillmentMethod.values
          .where((FulfillmentMethod method) => _fulfillmentMethods.value.contains(method))
          .map((FulfillmentMethod method) => method.apiValue)
          .toList(growable: false),
      autoAcceptOrders: _autoAcceptOrders.value,
    );
  }

  List<BusinessHourModel> _buildBusinessHours() {
    return BusinessDay.values
        .map(
          (BusinessDay day) => BusinessHourModel(
            day: day.apiValue,
            isOpen: _openStates[day]!.value,
            openTime: _openControllers[day]!.text.trim(),
            closeTime: _closeControllers[day]!.text.trim(),
          ),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        key: const ValueKey<String>('business_info_form'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          BusinessSectionCard(
            titleKey: 'general_information',
            subtitleKey: 'business_info_subtitle',
            child: Column(
              children: <Widget>[
                CustomTextField(
                  fieldKey: const ValueKey<String>('business_name_field'),
                  controller: _businessNameController,
                  labelText: 'business_name'.tr,
                  prefixIcon: Iconsax.shop,
                  validator: (String? value) => AppFormValidator.required(value, fieldKey: 'business_name'),
                ),
                CustomTextField(
                  fieldKey: const ValueKey<String>('legal_name_field'),
                  controller: _legalNameController,
                  labelText: 'legal_name'.tr,
                  prefixIcon: Iconsax.briefcase,
                ),
                CustomTextField(
                  fieldKey: const ValueKey<String>('tax_id_field'),
                  controller: _taxIdController,
                  labelText: 'tax_id'.tr,
                  prefixIcon: Iconsax.document_text,
                ),
                SizedBox(height: 12.sp),
                BusinessCategoryDropdown(selectedCategoryId: _businessCategoryId),
                CustomTextField(
                  fieldKey: const ValueKey<String>('business_email_field'),
                  controller: _emailController,
                  labelText: 'email'.tr,
                  prefixIcon: Iconsax.sms,
                  keyboardType: TextInputType.emailAddress,
                ),
                CustomTextField(
                  fieldKey: const ValueKey<String>('business_phone_field'),
                  controller: _phoneController,
                  labelText: 'phone'.tr,
                  prefixIcon: Iconsax.call,
                  keyboardType: TextInputType.phone,
                ),
                CustomTextField(
                  fieldKey: const ValueKey<String>('website_field'),
                  controller: _websiteController,
                  labelText: 'website'.tr,
                  prefixIcon: Iconsax.global,
                  keyboardType: TextInputType.url,
                ),
                CustomTextField(
                  fieldKey: const ValueKey<String>('service_area_field'),
                  controller: _serviceAreaController,
                  labelText: 'service_area'.tr,
                  prefixIcon: Iconsax.map,
                ),
                CustomTextField(
                  fieldKey: const ValueKey<String>('headquarters_field'),
                  controller: _headquartersController,
                  labelText: 'headquarters'.tr,
                  prefixIcon: Iconsax.location,
                ),
              ],
            ),
          ),
          SizedBox(height: 16.sp),
          BusinessSectionCard(
            titleKey: 'store_address',
            subtitleKey: 'store_address_subtitle',
            child: StoreAddressFields(
              line1Controller: _storeLine1Controller,
              cityController: _storeCityController,
              stateController: _storeStateController,
              countryController: _storeCountryController,
              postalCodeController: _storePostalCodeController,
            ),
          ),
          SizedBox(height: 16.sp),
          BusinessSectionCard(
            titleKey: 'business_hours',
            subtitleKey: 'business_hours_subtitle',
            child: BusinessHoursEditor(
              openStates: _openStates,
              openControllers: _openControllers,
              closeControllers: _closeControllers,
            ),
          ),
          SizedBox(height: 16.sp),
          BusinessSectionCard(
            titleKey: 'fulfillment_methods',
            subtitleKey: 'fulfillment_methods_subtitle',
            child: FulfillmentMethodsSelector(
              selectedMethods: _fulfillmentMethods,
              autoAcceptOrders: _autoAcceptOrders,
            ),
          ),
          SizedBox(height: 16.sp),
          Container(
            padding: AppPadding.p16,
            decoration: ShapeDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: AppRadius.r12Shape.copyWith(
                side: BorderSide(color: AppColors.primary.withValues(alpha: 0.18)),
              ),
            ),
            child: Row(
              children: <Widget>[
                Icon(Iconsax.info_circle, color: AppColors.primary, size: 18.sp),
                SizedBox(width: 8.sp),
                Expanded(
                  child: Text(
                    'business_info_note'.tr,
                    style: context.font10.copyWith(
                      color: context.theme.hintColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
