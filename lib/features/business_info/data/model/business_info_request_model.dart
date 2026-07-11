class BusinessInfoRequestModel {
  final String? businessName;
  final String? legalName;
  final String? taxId;
  final String? businessCategoryId;
  final String? email;
  final String? phone;
  final String? businessAddress;
  final List<String>? fulfillmentMethods;

  const BusinessInfoRequestModel({
    this.businessName,
    this.legalName,
    this.taxId,
    this.businessCategoryId,
    this.email,
    this.phone,
    this.businessAddress,
    this.fulfillmentMethods,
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
      if (fulfillmentMethods != null) 'fulfillmentMethods': fulfillmentMethods,
    };
  }

  bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
