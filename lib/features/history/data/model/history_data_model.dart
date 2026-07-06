import 'history_chart_point_model.dart';
import 'history_order_model.dart';
import 'history_performance_model.dart';
import 'history_rating_breakdown_model.dart';
import 'history_ratings_model.dart';
import 'history_revenue_model.dart';

class HistoryData {
  final String completionRate;
  final String completionTargetKey;
  final String completionDelta;
  final String weeklyRevenue;
  final String analyticsRevenue;
  final String analyticsRevenueDelta;
  final String analyticsCompletionDelta;
  final String rating;
  final String ratingSubtitleKey;
  final List<HistoryChartPointModel> revenuePoints;
  final List<HistoryChartPointModel> analyticsBars;
  final List<HistoryRatingBreakdownModel> ratings;
  final List<HistoryOrderModel> orders;

  const HistoryData({
    required this.completionRate,
    required this.completionTargetKey,
    required this.completionDelta,
    required this.weeklyRevenue,
    required this.analyticsRevenue,
    required this.analyticsRevenueDelta,
    required this.analyticsCompletionDelta,
    required this.rating,
    required this.ratingSubtitleKey,
    required this.revenuePoints,
    required this.analyticsBars,
    required this.ratings,
    required this.orders,
  });

  factory HistoryData.empty() => const HistoryData(
    completionRate: '0%',
    completionTargetKey: 'Target: 0%',
    completionDelta: '0%',
    weeklyRevenue: 'PKR 0.00',
    analyticsRevenue: 'PKR 0.00',
    analyticsRevenueDelta: '0%',
    analyticsCompletionDelta: '0%',
    rating: '0.0',
    ratingSubtitleKey: 'Based on 0 reviews',
    revenuePoints: <HistoryChartPointModel>[],
    analyticsBars: <HistoryChartPointModel>[],
    ratings: <HistoryRatingBreakdownModel>[],
    orders: <HistoryOrderModel>[],
  );

  factory HistoryData.fromApi({
    required HistoryPerformanceModel performance,
    required HistoryRevenueModel revenue,
    required HistoryRatingsModel ratings,
    required List<HistoryOrderModel> orders,
    required HistoryData fallback,
  }) {
    final List<HistoryChartPointModel> chartPoints = revenue.points.isEmpty
        ? fallback.revenuePoints
        : revenue.points;

    return HistoryData(
      completionRate: performance.completionRateText,
      completionTargetKey: performance.completionTargetText,
      completionDelta: performance.completionDeltaText,
      weeklyRevenue: performance.weeklyRevenueText,
      analyticsRevenue: revenue.totalRevenueText,
      analyticsRevenueDelta: revenue.deltaText,
      analyticsCompletionDelta: performance.completionDeltaText,
      rating: ratings.averageRatingText,
      ratingSubtitleKey: ratings.subtitleText,
      revenuePoints: chartPoints,
      analyticsBars: chartPoints,
      ratings: ratings.breakdown,
      orders: orders,
    );
  }

  factory HistoryData.fromPartialApi({
    required HistoryPerformanceModel? performance,
    required HistoryRevenueModel? revenue,
    required HistoryRatingsModel? ratings,
    required List<HistoryOrderModel> orders,
    required HistoryData fallback,
  }) {
    final List<HistoryChartPointModel> chartPoints = revenue == null || revenue.points.isEmpty
        ? fallback.revenuePoints
        : revenue.points;

    return HistoryData(
      completionRate: performance?.completionRateText ?? fallback.completionRate,
      completionTargetKey: performance?.completionTargetText ?? fallback.completionTargetKey,
      completionDelta: performance?.completionDeltaText ?? fallback.completionDelta,
      weeklyRevenue: performance?.weeklyRevenueText ?? fallback.weeklyRevenue,
      analyticsRevenue: revenue?.totalRevenueText ?? fallback.analyticsRevenue,
      analyticsRevenueDelta: revenue?.deltaText ?? fallback.analyticsRevenueDelta,
      analyticsCompletionDelta: performance?.completionDeltaText ?? fallback.analyticsCompletionDelta,
      rating: ratings?.averageRatingText ?? fallback.rating,
      ratingSubtitleKey: ratings?.subtitleText ?? fallback.ratingSubtitleKey,
      revenuePoints: chartPoints,
      analyticsBars: chartPoints,
      ratings: ratings?.breakdown ?? fallback.ratings,
      orders: orders,
    );
  }

  HistoryData copyWith({
    String? completionRate,
    String? completionTargetKey,
    String? completionDelta,
    String? weeklyRevenue,
    String? analyticsRevenue,
    String? analyticsRevenueDelta,
    String? analyticsCompletionDelta,
    String? rating,
    String? ratingSubtitleKey,
    List<HistoryChartPointModel>? revenuePoints,
    List<HistoryChartPointModel>? analyticsBars,
    List<HistoryRatingBreakdownModel>? ratings,
    List<HistoryOrderModel>? orders,
  }) {
    return HistoryData(
      completionRate: completionRate ?? this.completionRate,
      completionTargetKey: completionTargetKey ?? this.completionTargetKey,
      completionDelta: completionDelta ?? this.completionDelta,
      weeklyRevenue: weeklyRevenue ?? this.weeklyRevenue,
      analyticsRevenue: analyticsRevenue ?? this.analyticsRevenue,
      analyticsRevenueDelta: analyticsRevenueDelta ?? this.analyticsRevenueDelta,
      analyticsCompletionDelta: analyticsCompletionDelta ?? this.analyticsCompletionDelta,
      rating: rating ?? this.rating,
      ratingSubtitleKey: ratingSubtitleKey ?? this.ratingSubtitleKey,
      revenuePoints: revenuePoints ?? this.revenuePoints,
      analyticsBars: analyticsBars ?? this.analyticsBars,
      ratings: ratings ?? this.ratings,
      orders: orders ?? this.orders,
    );
  }
}
