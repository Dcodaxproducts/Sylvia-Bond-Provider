import 'dart:convert';

import 'package:http/http.dart';
import 'package:sylvia_bond_provider/core/api/api_result.dart';

import '../../data/model/models.dart';
import '../../data/repository/ratings_repo.dart';
import 'ratings_service.dart';

class RatingsServiceImpl implements RatingsService {
  final RatingsRepo ratingsRepo;

  const RatingsServiceImpl({required this.ratingsRepo});

  @override
  Future<RatingsData> getRatingsData({ReviewQueryModel query = const ReviewQueryModel(limit: 10)}) async {
    RatingsData data = RatingsData.empty();

    final ApiResult<Response> summaryResult = await ratingsRepo.getSummary();
    if (summaryResult case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? summary = _dataMap(response);
      if (summary != null) {
        data = _applySummary(data, summary);
      }
    }

    final ApiResult<Response> filterResult = await ratingsRepo.getFilterOptions();
    if (filterResult case Success<Response>(data: final Response response)) {
      final List<ReviewFilterOptionModel>? filters = _filterOptions(response);
      if (filters != null) {
        data = data.copyWith(filterOptions: filters);
      }
    }

    final ApiResult<Response> reviewsResult = await ratingsRepo.getReviews(query.toQueryParams());
    if (reviewsResult case Success<Response>(data: final Response response)) {
      final List<ReviewModel>? reviews = _reviewList(response);
      if (reviews != null) {
        data = data.copyWith(
          reviews: reviews,
          page: _paginationValue(response, 'page', fallback: query.page ?? 1),
          totalPages: _paginationValue(response, 'totalPages', fallback: 1),
        );
      }
    }

    return data;
  }

  @override
  Future<ReviewModel?> getReviewDetails(String id) async {
    final ApiResult<Response> result = await ratingsRepo.getReview(id);
    return _reviewFromResult(result);
  }

  @override
  Future<ReviewModel?> createResponse({
    required String id,
    required ReviewResponseRequestModel request,
  }) async {
    final ApiResult<Response> result = await ratingsRepo.createResponse(id, request.toJson());
    return _reviewFromResult(result);
  }

  @override
  Future<ReviewModel?> updateResponse({
    required String id,
    required ReviewResponseRequestModel request,
  }) async {
    final ApiResult<Response> result = await ratingsRepo.updateResponse(id, request.toJson());
    return _reviewFromResult(result);
  }

  @override
  Future<bool> deleteResponse(String id) async {
    final ApiResult<Response> result = await ratingsRepo.deleteResponse(id);
    return result is Success<Response>;
  }

  RatingsData _applySummary(RatingsData data, Map<String, dynamic> summary) {
    final int reviewCount = _int(summary['reviewCount']);
    return data.copyWith(
      averageRating: _rating(summary['averageRating']),
      reviewCountLabelKey: 'based_on_${reviewCount}_reviews',
      breakdown: _breakdown(summary['distribution'], reviewCount),
    );
  }

  List<RatingBreakdownModel> _breakdown(Object? distribution, int reviewCount) {
    final Map<String, dynamic> values = distribution is Map<String, dynamic>
        ? distribution
        : <String, dynamic>{};
    return List<RatingBreakdownModel>.generate(5, (int index) {
      final int stars = 5 - index;
      final int count = _int(values[stars.toString()]);
      final double value = reviewCount <= 0 ? 0 : count / reviewCount;
      final int percent = reviewCount <= 0 ? 0 : (value * 100).round();
      return RatingBreakdownModel(stars: stars, value: value, percent: '$percent%');
    });
  }

  List<ReviewFilterOptionModel>? _filterOptions(Response response) {
    final Object? data = _data(response);
    if (data is! Map<String, dynamic>) {
      return null;
    }
    final Object? responseFilters = data['responseFilters'];
    if (responseFilters is! List) {
      return <ReviewFilterOptionModel>[];
    }
    return responseFilters
        .whereType<Map<String, dynamic>>()
        .map(ReviewFilterOptionModel.fromJson)
        .toList(growable: false);
  }

  List<ReviewModel>? _reviewList(Response response) {
    final Object? data = _data(response);
    if (data is List) {
      return data.whereType<Map<String, dynamic>>().map(ReviewModel.fromJson).toList(growable: false);
    }
    if (data is Map<String, dynamic>) {
      final Object? items = data['items'] ?? data['reviews'];
      if (items is List) {
        return items.whereType<Map<String, dynamic>>().map(ReviewModel.fromJson).toList(growable: false);
      }
    }
    return null;
  }

  ReviewModel? _reviewFromResult(ApiResult<Response> result) {
    if (result case Success<Response>(data: final Response response)) {
      final Map<String, dynamic>? data = _dataMap(response);
      return data == null ? null : ReviewModel.fromJson(data);
    }
    return null;
  }

  Map<String, dynamic>? _dataMap(Response response) {
    final Object? data = _data(response);
    return data is Map<String, dynamic> ? data : null;
  }

  Object? _data(Response response) {
    if (response.body.isEmpty) {
      return null;
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded['data'];
    }
    return null;
  }

  int _paginationValue(Response response, String key, {required int fallback}) {
    if (response.body.isEmpty) {
      return fallback;
    }
    final Object? decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      return fallback;
    }
    final Object? meta = decoded['meta'];
    if (meta is Map<String, dynamic>) {
      return _int(meta[key], fallback: fallback);
    }
    return fallback;
  }

  String _rating(dynamic value) {
    final double rating = _double(value);
    if (rating == rating.truncateToDouble()) {
      return rating.toInt().toString();
    }
    return rating.toStringAsFixed(1);
  }

  int _int(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  double _double(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
