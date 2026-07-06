import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

class StoreAddressModel {
  final String line1;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final double? latitude;
  final double? longitude;

  const StoreAddressModel({
    required this.line1,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    this.latitude,
    this.longitude,
  });

  factory StoreAddressModel.fromJson(Map<String, dynamic> json) {
    return StoreAddressModel(
      line1: parseStringValue(json['line1']),
      city: parseStringValue(json['city']),
      state: parseStringValue(json['state']),
      country: parseStringValue(json['country']),
      postalCode: parseStringValue(json['postalCode']),
      latitude: parseNullableDouble(json['latitude']),
      longitude: parseNullableDouble(json['longitude']),
    );
  }

  factory StoreAddressModel.empty() {
    return const StoreAddressModel(line1: '', city: '', state: '', country: '', postalCode: '');
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (line1.isNotEmpty) 'line1': line1,
      if (city.isNotEmpty) 'city': city,
      if (state.isNotEmpty) 'state': state,
      if (country.isNotEmpty) 'country': country,
      if (postalCode.isNotEmpty) 'postalCode': postalCode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }
}
