class LocationRequestModel {
  final double latitude;
  final double longitude;
  final String? address;

  const LocationRequestModel({required this.latitude, required this.longitude, this.address});

  Map<String, dynamic> toJson() => <String, dynamic>{'lat': latitude, 'lng': longitude};
}

class RegisterRequestModel {
  final String email;
  final String password;
  final String businessName;
  final String businessCategoryId;
  final String businessAddress;
  final String? name;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? referralCode;
  final String? taxId;
  final LocationRequestModel? location;
  final List<String> fulfillmentMethods;
  final bool autoAcceptOrders;

  const RegisterRequestModel({
    required this.email,
    required this.password,
    required this.businessName,
    required this.businessCategoryId,
    required this.businessAddress,
    this.name,
    this.firstName,
    this.lastName,
    this.phone,
    this.referralCode,
    this.taxId,
    this.location,
    this.fulfillmentMethods = const <String>[],
    this.autoAcceptOrders = true,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
    'email': email,
    'password': password,
    'businessName': businessName,
    'businessCategoryId': businessCategoryId,
    'businessAddress': businessAddress,
    'autoAcceptOrders': autoAcceptOrders,
    if (name != null && name!.isNotEmpty) 'name': name,
    if (firstName != null && firstName!.isNotEmpty) 'firstName': firstName,
    if (lastName != null && lastName!.isNotEmpty) 'lastName': lastName,
    if (phone != null && phone!.isNotEmpty) 'phone': phone,
    if (referralCode != null && referralCode!.isNotEmpty) 'referralCode': referralCode,
    if (taxId != null && taxId!.isNotEmpty) 'taxId': taxId,
    if (location != null) 'location': location!.toJson(),
    if (fulfillmentMethods.isNotEmpty) 'fulfillmentMethods': fulfillmentMethods,
  };
}
