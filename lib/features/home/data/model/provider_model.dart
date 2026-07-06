import 'package:sylvia_bond_provider/features/home/data/model/value_parser.dart';

class HomeProviderModel {
  final String id;
  final String businessName;
  final String? avatarUrl;
  final String approvalStatus;
  final String status;

  const HomeProviderModel({
    required this.businessName,
    this.id = '',
    this.avatarUrl,
    this.approvalStatus = '',
    this.status = '',
  });

  factory HomeProviderModel.fromJson(Map<String, dynamic> json) {
    return HomeProviderModel(
      id: parseStringValue(json['id'], ''),
      businessName: parseStringValue(json['businessName'], 'dashboard_business_name'),
      avatarUrl: json['avatarUrl'] is String ? json['avatarUrl'] as String : null,
      approvalStatus: parseStringValue(json['approvalStatus'], ''),
      status: parseStringValue(json['status'], ''),
    );
  }
}
