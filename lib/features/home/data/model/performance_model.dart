import 'package:sylvia_bond_provider/features/home/data/model/value_parser.dart';

class HomePerformanceModel {
  final String range;
  final List<String> labels;
  final List<double> values;
  final String currency;

  const HomePerformanceModel({
    required this.range,
    required this.labels,
    required this.values,
    required this.currency,
  });

  factory HomePerformanceModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawLabels = json['labels'];
    final dynamic rawValues = json['values'];

    return HomePerformanceModel(
      range: parseStringValue(json['range'], 'WEEKLY'),
      labels: rawLabels is List
          ? rawLabels.map((dynamic label) => label.toString()).toList(growable: false)
          : const <String>[],
      values: rawValues is List ? rawValues.map(parseDoubleValue).toList(growable: false) : const <double>[],
      currency: parseStringValue(json['currency'], ''),
    );
  }

  factory HomePerformanceModel.empty() =>
      const HomePerformanceModel(range: 'WEEKLY', labels: <String>[], values: <double>[], currency: '');

  List<String> get displayLabels {
    if (labels.length >= 7) return <String>[labels.first, labels[2], labels[4], labels.last];
    if (labels.length >= 4) return <String>[labels.first, labels[1], labels[2], labels.last];
    return labels;
  }
}
