import 'history_chart_point_model.dart';
import 'history_value_parser.dart';

class HistoryRevenueModel {
  final double totalRevenue;
  final String currency;
  final double deltaPercent;
  final List<HistoryChartPointModel> points;

  const HistoryRevenueModel({
    this.totalRevenue = 0,
    this.currency = 'PKR',
    this.deltaPercent = 0,
    this.points = const <HistoryChartPointModel>[],
  });

  factory HistoryRevenueModel.fromJson(Map<String, dynamic> json) {
    final String currency = HistoryValueParser.stringValue(json['currency'], fallback: 'PKR');
    final List<dynamic> rawPoints = json['points'] is List<dynamic>
        ? json['points'] as List<dynamic>
        : <dynamic>[];
    final List<double> values = rawPoints
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> point) => HistoryValueParser.doubleValue(point['value']))
        .toList(growable: false);
    final double maxValue = values.isEmpty ? 0 : values.reduce((double a, double b) => a > b ? a : b);

    return HistoryRevenueModel(
      totalRevenue: HistoryValueParser.doubleValue(json['totalRevenue']),
      currency: currency,
      deltaPercent: HistoryValueParser.doubleValue(json['deltaPercent']),
      points: rawPoints
          .whereType<Map<String, dynamic>>()
          .map((Map<String, dynamic> point) {
            return HistoryChartPointModel.fromRevenueJson(point, currency: currency, maxValue: maxValue);
          })
          .toList(growable: false),
    );
  }

  String get totalRevenueText => HistoryValueParser.money(totalRevenue, currency: currency);
  String get deltaText => HistoryValueParser.percent(deltaPercent, signed: true);
}
