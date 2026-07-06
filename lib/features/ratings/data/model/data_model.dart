import 'package:sylvia_bond_provider/features/ratings/data/model/breakdown_model.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/filter_option_model.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/review_model.dart';

class RatingsData {
  final String averageRating;
  final String maxRating;
  final String reviewCountLabelKey;
  final List<RatingBreakdownModel> breakdown;
  final List<ReviewFilterOptionModel> filterOptions;
  final List<ReviewModel> reviews;
  final int page;
  final int totalPages;

  const RatingsData({
    required this.averageRating,
    required this.maxRating,
    required this.reviewCountLabelKey,
    required this.breakdown,
    required this.filterOptions,
    required this.reviews,
    this.page = 1,
    this.totalPages = 1,
  });

  bool get hasMoreReviews => page < totalPages;

  factory RatingsData.empty() => const RatingsData(
    averageRating: '0.0',
    maxRating: '/ 5',
    reviewCountLabelKey: 'based_on_0_reviews',
    breakdown: <RatingBreakdownModel>[],
    filterOptions: <ReviewFilterOptionModel>[],
    reviews: <ReviewModel>[],
    page: 1,
    totalPages: 1,
  );

  RatingsData copyWith({
    String? averageRating,
    String? maxRating,
    String? reviewCountLabelKey,
    List<RatingBreakdownModel>? breakdown,
    List<ReviewFilterOptionModel>? filterOptions,
    List<ReviewModel>? reviews,
    int? page,
    int? totalPages,
  }) {
    return RatingsData(
      averageRating: averageRating ?? this.averageRating,
      maxRating: maxRating ?? this.maxRating,
      reviewCountLabelKey: reviewCountLabelKey ?? this.reviewCountLabelKey,
      breakdown: breakdown ?? this.breakdown,
      filterOptions: filterOptions ?? this.filterOptions,
      reviews: reviews ?? this.reviews,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}
