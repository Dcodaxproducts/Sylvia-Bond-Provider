import 'package:sylvia_bond_provider/features/payouts/data/model/chart_point_model.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/value_parser.dart';

class EarningsChartModel {
  final List<PayoutChartPointModel> points;
  final double maxAmount;

  const EarningsChartModel({required this.points, required this.maxAmount});

  factory EarningsChartModel.fromData(Object? data) {
    final List<Map<String, dynamic>> rows = _rowsFromData(data);
    final List<double> amounts = rows
        .map((Map<String, dynamic> row) => payoutDouble(row['amount'] ?? row['value'] ?? row['total']))
        .toList(growable: false);
    final double maxAmount = amounts.fold<double>(
      0,
      (double max, double amount) => amount > max ? amount : max,
    );

    return EarningsChartModel(
      maxAmount: maxAmount,
      points: List<PayoutChartPointModel>.generate(rows.length, (int index) {
        final Map<String, dynamic> row = rows[index];
        final String label = payoutString(
          row['label'] ?? row['period'] ?? row['date'],
          fallback: 'day_${index + 1}',
        );
        final double normalized = maxAmount <= 0
            ? 0.2
            : (amounts[index] / maxAmount).clamp(0.12, 1).toDouble();
        return PayoutChartPointModel(labelKey: label, normalizedValue: normalized);
      }),
    );
  }
}

List<Map<String, dynamic>> _rowsFromData(Object? data) {
  if (data is List) {
    return data.whereType<Map<String, dynamic>>().toList(growable: false);
  }
  if (data is Map<String, dynamic>) {
    final Object? rows = data['points'] ?? data['chart'] ?? data['items'] ?? data['data'];
    if (rows is List) {
      return rows.whereType<Map<String, dynamic>>().toList(growable: false);
    }
  }
  return <Map<String, dynamic>>[];
}
