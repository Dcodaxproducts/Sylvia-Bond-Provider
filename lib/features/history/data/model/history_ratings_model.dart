import 'history_rating_breakdown_model.dart';
import 'history_value_parser.dart';

class HistoryRatingsModel {
  final double averageRating;
  final int reviewCount;
  final Map<int, int> distribution;

  const HistoryRatingsModel({
    this.averageRating = 0,
    this.reviewCount = 0,
    this.distribution = const <int, int>{},
  });

  factory HistoryRatingsModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> rawDistribution = json['distribution'] is Map<String, dynamic>
        ? json['distribution'] as Map<String, dynamic>
        : <String, dynamic>{};

    return HistoryRatingsModel(
      averageRating: HistoryValueParser.doubleValue(json['averageRating']),
      reviewCount: HistoryValueParser.intValue(json['reviewCount']),
      distribution: <int, int>{
        for (final MapEntry<String, dynamic> entry in rawDistribution.entries)
          if (int.tryParse(entry.key) != null) int.parse(entry.key): HistoryValueParser.intValue(entry.value),
      },
    );
  }

  String get averageRatingText => averageRating.toStringAsFixed(1);
  String get subtitleText => 'Based on $reviewCount reviews';

  List<HistoryRatingBreakdownModel> get breakdown {
    final int total = distribution.values.fold<int>(0, (int sum, int value) => sum + value);
    return <int>[5, 4, 3, 2, 1]
        .map((int stars) {
          final int count = distribution[stars] ?? 0;
          final double value = total == 0 ? 0 : count / total;
          final int percent = total == 0 ? 0 : ((count / total) * 100).round();
          return HistoryRatingBreakdownModel(
            labelKey: switch (stars) {
              5 => 'five_stars',
              4 => 'four_stars',
              3 => 'three_stars',
              2 => 'two_stars',
              _ => 'one_star',
            },
            value: value,
            percent: '$percent%',
          );
        })
        .toList(growable: false);
  }
}
