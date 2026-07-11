import 'package:sylvia_bond_provider/features/business_info/data/enum/fulfillment_method.dart';
import 'package:sylvia_bond_provider/features/business_info/data/model/models.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/business_category_dropdown.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/business_section_card.dart';
import 'package:sylvia_bond_provider/features/business_info/presentation/widgets/business/fulfillment_methods_selector.dart';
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
  late final TextEditingController _businessAddressController;
  late final ValueNotifier<String> _businessCategoryId;
  late final ValueNotifier<Set<FulfillmentMethod>> _fulfillmentMethods;

  @override
  void initState() {
    super.initState();
    _businessNameController = TextEditingController();
    _legalNameController = TextEditingController();
    _taxIdController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _businessAddressController = TextEditingController();
    _businessCategoryId = ValueNotifier<String>('');
    _fulfillmentMethods = ValueNotifier<Set<FulfillmentMethod>>(<FulfillmentMethod>{});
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
    _businessAddressController.dispose();
    _businessCategoryId.dispose();
    _fulfillmentMethods.dispose();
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
    _businessAddressController.text = businessInfo.businessAddress;
    _businessCategoryId.value = businessInfo.businessCategoryId;
    _fulfillmentMethods.value = _parseFulfillmentMethods(businessInfo.fulfillmentMethods);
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
      businessAddress: _businessAddressController.text.trim(),
      fulfillmentMethods: FulfillmentMethod.values
          .where((FulfillmentMethod method) => _fulfillmentMethods.value.contains(method))
          .map((FulfillmentMethod method) => method.apiValue)
          .toList(growable: false),
    );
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
                  fieldKey: const ValueKey<String>('business_address_field'),
                  controller: _businessAddressController,
                  labelText: 'business_address'.tr,
                  prefixIcon: Iconsax.location,
                  validator: (String? value) =>
                      AppFormValidator.required(value, fieldKey: 'business_address'),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.sp),
          BusinessSectionCard(
            titleKey: 'fulfillment_methods',
            subtitleKey: 'fulfillment_methods_subtitle',
            child: FulfillmentMethodsSelector(selectedMethods: _fulfillmentMethods),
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
