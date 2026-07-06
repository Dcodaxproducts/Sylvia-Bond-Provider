import 'package:sylvia_bond_provider/features/home/data/model/value_parser.dart';

class HomeOperationalSummaryModel {
  final int todayOrders;
  final int pendingOrders;
  final int activeOffers;
  final int totalItems;
  final String? todayOrdersBadge;

  const HomeOperationalSummaryModel({
    this.todayOrders = 0,
    this.pendingOrders = 0,
    this.activeOffers = 0,
    this.totalItems = 0,
    this.todayOrdersBadge,
  });

  factory HomeOperationalSummaryModel.fromJson(Map<String, dynamic> json) {
    return HomeOperationalSummaryModel(
      todayOrders: parseIntValue(json['todayOrders']),
      pendingOrders: parseIntValue(json['pendingOrders']),
      activeOffers: parseIntValue(json['activeOffers']),
      totalItems: parseIntValue(json['totalItems']),
      todayOrdersBadge: json['todayOrdersBadge'] is String ? json['todayOrdersBadge'] as String : null,
    );
  }
}
