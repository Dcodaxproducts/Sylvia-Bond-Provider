import 'history_value_parser.dart';

class HistoryPerformanceModel {
  final double completionRate;
  final double completionRateTarget;
  final double completionDelta;
  final double weeklyRevenue;
  final double weeklyRevenueDelta;
  final int totalOrders;
  final int completedOrders;
  final int pendingOrders;
  final int cancelledOrders;
  final String currency;

  const HistoryPerformanceModel({
    this.completionRate = 0,
    this.completionRateTarget = 95,
    this.completionDelta = 0,
    this.weeklyRevenue = 0,
    this.weeklyRevenueDelta = 0,
    this.totalOrders = 0,
    this.completedOrders = 0,
    this.pendingOrders = 0,
    this.cancelledOrders = 0,
    this.currency = 'PKR',
  });

  factory HistoryPerformanceModel.fromJson(Map<String, dynamic> json) {
    return HistoryPerformanceModel(
      completionRate: HistoryValueParser.doubleValue(json['completionRate']),
      completionRateTarget: HistoryValueParser.doubleValue(json['completionRateTarget'], fallback: 95),
      completionDelta: HistoryValueParser.doubleValue(json['completionDelta']),
      weeklyRevenue: HistoryValueParser.doubleValue(json['weeklyRevenue']),
      weeklyRevenueDelta: HistoryValueParser.doubleValue(json['weeklyRevenueDelta']),
      totalOrders: HistoryValueParser.intValue(json['totalOrders']),
      completedOrders: HistoryValueParser.intValue(json['completedOrders']),
      pendingOrders: HistoryValueParser.intValue(json['pendingOrders']),
      cancelledOrders: HistoryValueParser.intValue(json['cancelledOrders']),
      currency: HistoryValueParser.stringValue(json['currency'], fallback: 'PKR'),
    );
  }

  String get completionRateText => HistoryValueParser.percent(completionRate);
  String get completionTargetText => 'Target: ${HistoryValueParser.percent(completionRateTarget)}';
  String get completionDeltaText => HistoryValueParser.percent(completionDelta, signed: true);
  String get weeklyRevenueText => HistoryValueParser.money(weeklyRevenue, currency: currency);
  String get weeklyRevenueDeltaText => HistoryValueParser.percent(weeklyRevenueDelta, signed: true);
}
