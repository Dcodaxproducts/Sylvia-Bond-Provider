import 'package:iconsax/iconsax.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/features/home/data/model/metric_model.dart';
import 'package:sylvia_bond_provider/features/home/data/model/operational_summary_model.dart';
import 'package:sylvia_bond_provider/features/home/data/model/performance_model.dart';
import 'package:sylvia_bond_provider/features/home/data/model/provider_model.dart';
import 'package:sylvia_bond_provider/features/home/data/model/recent_order_model.dart';

class HomeDashboardModel {
  final HomeProviderModel provider;
  final HomeOperationalSummaryModel operationalSummary;
  final HomePerformanceModel performance;
  final List<HomeRecentOrderModel> recentOrders;

  const HomeDashboardModel({
    required this.provider,
    required this.operationalSummary,
    required this.performance,
    required this.recentOrders,
  });

  factory HomeDashboardModel.fromJson(Map<String, dynamic> json) {
    final dynamic provider = json['provider'];
    final dynamic operationalSummary = json['operationalSummary'];
    final dynamic performance = json['performance'];
    final dynamic recentOrders = json['recentOrders'];

    return HomeDashboardModel(
      provider: provider is Map<String, dynamic>
          ? HomeProviderModel.fromJson(provider)
          : const HomeProviderModel(businessName: ''),
      operationalSummary: operationalSummary is Map<String, dynamic>
          ? HomeOperationalSummaryModel.fromJson(operationalSummary)
          : const HomeOperationalSummaryModel(),
      performance: performance is Map<String, dynamic>
          ? HomePerformanceModel.fromJson(performance)
          : HomePerformanceModel.empty(),
      recentOrders: recentOrders is List
          ? recentOrders
                .whereType<Map<String, dynamic>>()
                .map(HomeRecentOrderModel.fromJson)
                .toList(growable: false)
          : const <HomeRecentOrderModel>[],
    );
  }

  factory HomeDashboardModel.empty() => HomeDashboardModel(
    provider: const HomeProviderModel(businessName: ''),
    operationalSummary: const HomeOperationalSummaryModel(),
    performance: HomePerformanceModel.empty(),
    recentOrders: const <HomeRecentOrderModel>[],
  );

  List<HomeMetricModel> get metrics => <HomeMetricModel>[
    HomeMetricModel(
      value: operationalSummary.todayOrders.toString(),
      labelKey: 'todays_orders',
      icon: Iconsax.bag_tick,
      color: AppColors.primary,
      badgeText: operationalSummary.todayOrdersBadge,
    ),
    HomeMetricModel(
      value: operationalSummary.pendingOrders.toString(),
      labelKey: 'pending_orders',
      icon: Iconsax.bag_timer,
      color: AppColors.primary,
    ),
    HomeMetricModel(
      value: operationalSummary.activeOffers.toString(),
      labelKey: 'active_offers',
      icon: Iconsax.ticket_discount,
      color: AppColors.primary,
    ),
    HomeMetricModel(
      value: operationalSummary.totalItems.toString(),
      labelKey: 'total_items',
      icon: Iconsax.briefcase,
      color: AppColors.primary,
    ),
  ];

  HomeDashboardModel copyWith({
    HomeProviderModel? provider,
    HomeOperationalSummaryModel? operationalSummary,
    HomePerformanceModel? performance,
    List<HomeRecentOrderModel>? recentOrders,
  }) {
    return HomeDashboardModel(
      provider: provider ?? this.provider,
      operationalSummary: operationalSummary ?? this.operationalSummary,
      performance: performance ?? this.performance,
      recentOrders: recentOrders ?? this.recentOrders,
    );
  }
}
