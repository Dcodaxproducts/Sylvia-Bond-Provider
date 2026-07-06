import 'business_hour_model.dart';
import 'store_address_model.dart';

class BusinessInfoRequestModel {
  final String? businessName;
  final String? legalName;
  final String? taxId;
  final String? businessCategoryId;
  final String? email;
  final String? phone;
  final String? businessAddress;
  final String? serviceArea;
  final String? headquarters;
  final String? website;
  final StoreAddressModel? storeAddress;
  final List<BusinessHourModel>? businessHours;
  final List<String>? fulfillmentMethods;
  final bool? autoAcceptOrders;

  const BusinessInfoRequestModel({
    this.businessName,
    this.legalName,
    this.taxId,
    this.businessCategoryId,
    this.email,
    this.phone,
    this.businessAddress,
    this.serviceArea,
    this.headquarters,
    this.website,
    this.storeAddress,
    this.businessHours,
    this.fulfillmentMethods,
    this.autoAcceptOrders,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (_hasValue(businessName)) 'businessName': businessName,
      if (_hasValue(legalName)) 'legalName': legalName,
      if (_hasValue(taxId)) 'taxId': taxId,
      if (_hasValue(businessCategoryId)) 'businessCategoryId': businessCategoryId,
      if (_hasValue(email)) 'email': email,
      if (_hasValue(phone)) 'phone': phone,
      if (_hasValue(businessAddress)) 'businessAddress': businessAddress,
      if (_hasValue(serviceArea)) 'serviceArea': serviceArea,
      if (_hasValue(headquarters)) 'headquarters': headquarters,
      if (_hasValue(website)) 'website': website,
      if (storeAddress != null && storeAddress!.toJson().isNotEmpty) 'storeAddress': storeAddress!.toJson(),
      if (businessHours != null)
        'businessHours': businessHours!.map((BusinessHourModel hour) => hour.toJson()).toList(),
      if (fulfillmentMethods != null) 'fulfillmentMethods': fulfillmentMethods,
      if (autoAcceptOrders != null) 'autoAcceptOrders': autoAcceptOrders,
    };
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
