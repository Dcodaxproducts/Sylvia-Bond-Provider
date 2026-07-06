import 'business_hour_model.dart';
import 'business_info_request_model.dart';
import 'store_address_model.dart';
import 'package:sylvia_bond_provider/core/utils/value_parser.dart';

class BusinessInfoModel {
  final String businessName;
  final String legalName;
  final String taxId;
  final String businessCategoryId;
  final String categoryKey;
  final String email;
  final String phone;
  final String businessAddress;
  final String serviceArea;
  final String headquarters;
  final String website;
  final StoreAddressModel storeAddress;
  final List<BusinessHourModel> businessHours;
  final List<String> fulfillmentMethods;
  final bool autoAcceptOrders;
  final bool verificationRequired;
  final String approvalStatus;
  final String status;

  const BusinessInfoModel({
    required this.businessName,
    required this.legalName,
    required this.taxId,
    required this.businessCategoryId,
    required this.categoryKey,
    required this.email,
    required this.phone,
    required this.businessAddress,
    required this.serviceArea,
    required this.headquarters,
    required this.website,
    required this.storeAddress,
    required this.businessHours,
    required this.fulfillmentMethods,
    required this.autoAcceptOrders,
    required this.verificationRequired,
    required this.approvalStatus,
    required this.status,
  });

  factory BusinessInfoModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> businessCategory = parseMap(json['businessCategory']);

    return BusinessInfoModel(
      businessName: parseStringValue(json['businessName']),
      legalName: parseStringValue(json['legalName']),
      taxId: parseStringValue(json['taxId']),
      businessCategoryId: parseStringValue(json['businessCategoryId'] ?? businessCategory['id']),
      categoryKey: parseStringValue(businessCategory['name'], parseStringValue(json['businessCategoryName'])),
      email: parseStringValue(json['email']),
      phone: parseStringValue(json['phone']),
      businessAddress: parseStringValue(json['businessAddress']),
      serviceArea: parseStringValue(json['serviceArea']),
      headquarters: parseStringValue(json['headquarters']),
      website: parseStringValue(json['website']),
      storeAddress: StoreAddressModel.fromJson(parseMap(json['storeAddress'])),
      businessHours: parseMapList(
        json['businessHours'],
      ).map(BusinessHourModel.fromJson).toList(growable: false),
      fulfillmentMethods: parseStringList(json['fulfillmentMethods']),
      autoAcceptOrders: parseBoolValue(json['autoAcceptOrders']),
      verificationRequired: parseBoolValue(json['verificationRequired']),
      approvalStatus: parseStringValue(json['approvalStatus']),
      status: parseStringValue(json['status']),
    );
  }

  factory BusinessInfoModel.empty() {
    return BusinessInfoModel(
      businessName: '',
      legalName: '',
      taxId: '',
      businessCategoryId: '',
      categoryKey: '',
      email: '',
      phone: '',
      businessAddress: '',
      serviceArea: '',
      headquarters: '',
      website: '',
      storeAddress: StoreAddressModel.empty(),
      businessHours: const <BusinessHourModel>[],
      fulfillmentMethods: const <String>[],
      autoAcceptOrders: false,
      verificationRequired: false,
      approvalStatus: '',
      status: '',
    );
  }

  BusinessInfoRequestModel toRequest() {
    return BusinessInfoRequestModel(
      businessName: businessName,
      legalName: legalName,
      taxId: taxId,
      businessCategoryId: businessCategoryId,
      email: email,
      phone: phone,
      businessAddress: businessAddress,
      serviceArea: serviceArea,
      headquarters: headquarters,
      website: website,
      storeAddress: storeAddress,
      businessHours: businessHours,
      fulfillmentMethods: fulfillmentMethods,
      autoAcceptOrders: autoAcceptOrders,
    );
  }

  BusinessInfoModel copyWith({
    String? businessName,
    String? legalName,
    String? taxId,
    String? businessCategoryId,
    String? categoryKey,
    String? email,
    String? phone,
    String? businessAddress,
    String? serviceArea,
    String? headquarters,
    String? website,
    StoreAddressModel? storeAddress,
    List<BusinessHourModel>? businessHours,
    List<String>? fulfillmentMethods,
    bool? autoAcceptOrders,
    bool? verificationRequired,
    String? approvalStatus,
    String? status,
  }) {
    return BusinessInfoModel(
      businessName: businessName ?? this.businessName,
      legalName: legalName ?? this.legalName,
      taxId: taxId ?? this.taxId,
      businessCategoryId: businessCategoryId ?? this.businessCategoryId,
      categoryKey: categoryKey ?? this.categoryKey,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      businessAddress: businessAddress ?? this.businessAddress,
      serviceArea: serviceArea ?? this.serviceArea,
      headquarters: headquarters ?? this.headquarters,
      website: website ?? this.website,
      storeAddress: storeAddress ?? this.storeAddress,
      businessHours: businessHours ?? this.businessHours,
      fulfillmentMethods: fulfillmentMethods ?? this.fulfillmentMethods,
      autoAcceptOrders: autoAcceptOrders ?? this.autoAcceptOrders,
      verificationRequired: verificationRequired ?? this.verificationRequired,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      status: status ?? this.status,
    );
  }
}
