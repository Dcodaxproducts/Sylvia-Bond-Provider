import 'history_value_parser.dart';

class HistoryChartPointModel {
  final String labelKey;
  final String valueLabel;
  final double normalizedValue;

  const HistoryChartPointModel({
    required this.labelKey,
    required this.valueLabel,
    required this.normalizedValue,
  });

  factory HistoryChartPointModel.fromRevenueJson(
    Map<String, dynamic> json, {
    required String currency,
    required double maxValue,
  }) {
    final double value = HistoryValueParser.doubleValue(json['value']);
    return HistoryChartPointModel(
      labelKey: HistoryValueParser.stringValue(json['label'], fallback: ''),
      valueLabel: HistoryValueParser.money(value, currency: currency),
      normalizedValue: HistoryValueParser.normalized(value, maxValue),
    );
  }
}
