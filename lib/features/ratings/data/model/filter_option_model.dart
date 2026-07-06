import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';

class ReviewFilterOptionModel {
  final String key;
  final String label;
  final ReviewStatus status;

  const ReviewFilterOptionModel({required this.key, required this.label, required this.status});

  factory ReviewFilterOptionModel.fromJson(Map<String, dynamic> json) {
    final String key = json['key']?.toString() ?? '';
    return ReviewFilterOptionModel(
      key: key,
      label: json['label']?.toString() ?? '',
      status: _statusForKey(key),
    );
  }
}

ReviewStatus _statusForKey(String key) {
  for (final ReviewStatus status in ReviewStatus.values) {
    if (status.apiValue == key) {
      return status;
    }
  }
  return ReviewStatus.all;
}
