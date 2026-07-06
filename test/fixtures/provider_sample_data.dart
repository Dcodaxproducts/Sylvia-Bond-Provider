import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/core/utils/images.dart';
import 'package:sylvia_bond_provider/features/history/data/enum/history_order_status.dart';
import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/features/home/data/model/models.dart';
import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/features/items/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/orders/data/enum/assigned_order_status.dart';
import 'package:sylvia_bond_provider/features/orders/data/model/models.dart';
import 'package:sylvia_bond_provider/features/payouts/data/enum/payout_status.dart';
import 'package:sylvia_bond_provider/features/payouts/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';

class HomeData {
  HomeData._();

  static const List<HomeMetricModel> metrics = <HomeMetricModel>[
    HomeMetricModel(value: '24', labelKey: 'todays_orders', icon: Iconsax.bag_tick, color: AppColors.primary),
    HomeMetricModel(
      value: '12',
      labelKey: 'pending_orders',
      icon: Iconsax.bag_timer,
      color: AppColors.primary,
    ),
    HomeMetricModel(
      value: '5',
      labelKey: 'active_offers',
      icon: Iconsax.ticket_discount,
      color: AppColors.primary,
    ),
    HomeMetricModel(value: '128', labelKey: 'total_items', icon: Iconsax.briefcase, color: AppColors.primary),
  ];

  static const List<HomeRecentOrderModel> recentOrders = <HomeRecentOrderModel>[
    HomeRecentOrderModel(
      titleKey: 'nike_air_max_270',
      metaKey: 'nike_air_order_meta',
      amount: r'$120.00',
      statusKey: 'paid',
      badgeLabel: 'N',
      thumbnailIcon: Iconsax.shopping_bag,
      statusColor: Color(0xFF16A34A),
      accentColor: Color(0xFFDC2626),
    ),
  ];
}

class ItemsData {
  ItemsData._();

  static const List<String> filters = <String>['all_items', 'in_stock', 'active', 'out_of_stock', 'draft'];

  static const List<InventoryItemModel> items = <InventoryItemModel>[
    InventoryItemModel(
      id: 'premium_cotton_tee',
      titleKey: 'premium_cotton_tee',
      price: r'$24.00',
      stockKey: 'cotton_units_available',
      imageAsset: Images.giftIcon,
      accentColor: Color(0xFFCBD5E1),
      availability: ItemAvailability.active,
    ),
    InventoryItemModel(
      id: 'slate_minimalist_watch',
      titleKey: 'slate_minimalist_watch',
      price: r'$120.00',
      stockKey: 'out_of_stock',
      imageAsset: Images.anniversaryIcon,
      accentColor: Color(0xFF94A3B8),
      availability: ItemAvailability.inactive,
    ),
    InventoryItemModel(
      id: 'velocity_runners',
      titleKey: 'velocity_runners',
      price: r'$89.99',
      stockKey: 'runner_units_available',
      imageAsset: Images.birthdayIcon,
      accentColor: Color(0xFFDC2626),
      availability: ItemAvailability.active,
    ),
    InventoryItemModel(
      id: 'classic_aviators',
      titleKey: 'classic_aviators',
      price: r'$55.00',
      stockKey: 'aviator_units_available',
      imageAsset: Images.groupGiftIcon,
      accentColor: Color(0xFF111827),
      availability: ItemAvailability.active,
    ),
    InventoryItemModel(
      id: 'studio_headphones',
      titleKey: 'studio_headphones',
      price: r'$199.00',
      stockKey: 'headphone_units_available',
      imageAsset: Images.paymentGiftIcon,
      accentColor: Color(0xFF0F172A),
      availability: ItemAvailability.active,
    ),
  ];

  static List<InventoryItemModel> filteredItems({
    required List<InventoryItemModel> items,
    required String searchQuery,
    required String filterKey,
  }) {
    final String normalizedQuery = searchQuery.trim().toLowerCase();
    return items
        .where((InventoryItemModel item) {
          final bool matchesSearch =
              normalizedQuery.isEmpty || item.titleKey.toLowerCase().contains(normalizedQuery);
          final bool matchesFilter = switch (filterKey) {
            'all_items' => true,
            'in_stock' => item.stockKey != 'out_of_stock',
            'active' => item.availability.isActive,
            'out_of_stock' => item.stockKey == 'out_of_stock',
            'draft' => item.availability == ItemAvailability.pending,
            _ => true,
          };
          return matchesSearch && matchesFilter;
        })
        .toList(growable: false);
  }
}

class OffersData {
  OffersData._();

  static const List<OfferModel> offers = <OfferModel>[
    OfferModel(
      id: 'summer_flash_sale',
      titleKey: 'summer_flash_sale',
      descriptionKey: 'summer_flash_sale_description',
      timingKey: 'ends_in_3_days',
      actionKey: 'manage',
      imageAsset: Images.giftIcon,
      status: OfferStatus.active,
    ),
    OfferModel(
      id: 'back_to_school_promo',
      titleKey: 'back_to_school_promo',
      descriptionKey: 'back_to_school_promo_description',
      timingKey: 'starts_aug_15_2024',
      actionKey: 'edit',
      imageAsset: Images.anniversaryIcon,
      status: OfferStatus.scheduled,
    ),
    OfferModel(
      id: 'first_time_buyer_perk',
      titleKey: 'first_time_buyer_perk',
      descriptionKey: 'first_time_buyer_perk_description',
      timingKey: 'ongoing',
      actionKey: 'manage',
      imageAsset: Images.birthdayIcon,
      status: OfferStatus.active,
    ),
    OfferModel(
      id: 'labor_day_weekend',
      titleKey: 'labor_day_weekend',
      descriptionKey: 'labor_day_weekend_description',
      timingKey: 'starts_sep_1_2024',
      actionKey: 'edit',
      imageAsset: Images.groupGiftIcon,
      status: OfferStatus.scheduled,
    ),
  ];
}

class AssignedOrdersData {
  AssignedOrdersData._();

  static const List<AssignedOrderSummaryModel> summaries = <AssignedOrderSummaryModel>[
    AssignedOrderSummaryModel(titleKey: 'todays_volume', valueKey: 'orders_today_count'),
    AssignedOrderSummaryModel(titleKey: 'revenue', valueKey: 'orders_revenue_total'),
  ];

  static const List<AssignedOrderModel> orders = <AssignedOrderModel>[
    AssignedOrderModel(
      idKey: 'order_10293',
      metaKey: 'order_10293_meta',
      amount: r'$142.00',
      primaryItemKey: 'multiple_items',
      extraItemsCount: 1,
      status: AssignedOrderStatus.pending,
      rawStatus: 'PENDING',
    ),
    AssignedOrderModel(
      id: 'provider-order-2',
      idKey: 'order_10292',
      metaKey: 'order_10292_meta',
      amount: r'$245.00',
      primaryItemKey: 'speed_runner_neo',
      extraItemsCount: 0,
      status: AssignedOrderStatus.processing,
      rawStatus: 'PROCESSING',
    ),
    AssignedOrderModel(
      id: 'provider-order-3',
      idKey: 'order_10291',
      metaKey: 'order_10291_meta',
      amount: r'$88.00',
      primaryItemKey: 'multiple_items',
      extraItemsCount: 2,
      status: AssignedOrderStatus.processing,
      rawStatus: 'PROCESSING',
    ),
  ];
}

class OrderDetailsData {
  OrderDetailsData._();

  static const List<OrderTimelineStepModel> timeline = <OrderTimelineStepModel>[
    OrderTimelineStepModel(
      titleKey: 'timeline_ordered',
      subtitleKey: 'timeline_ordered_meta',
      completed: true,
      active: false,
    ),
  ];

  static const List<OrderDetailItemModel> items = <OrderDetailItemModel>[
    OrderDetailItemModel(
      titleKey: 'speed_runner_neo',
      subtitleKey: 'speed_runner_neo_meta',
      quantityKey: 'quantity_one',
      amount: r'$125.00',
    ),
  ];

  static OrderDetailsModel detailsFor(String orderIdKey) {
    return OrderDetailsModel(
      idKey: orderIdKey,
      placedAtKey: 'order_detail_placed_at',
      customer: const OrderCustomerModel(nameKey: 'alex_thompson', metaKey: 'alex_thompson_meta'),
      status: AssignedOrderStatus.shipped,
      rawStatus: 'SHIPPED',
      timeline: timeline,
      items: items,
      subtotal: r'$125.00',
      shipping: r'$0.00',
      total: r'$125.00',
    );
  }
}

class OrderNotificationsData {
  OrderNotificationsData._();

  static const List<OrderNotificationSectionModel> sections = <OrderNotificationSectionModel>[
    OrderNotificationSectionModel(
      titleKey: 'today',
      notifications: <OrderNotificationModel>[
        OrderNotificationModel(
          titleKey: 'new_order_1204',
          bodyKey: 'new_order_1204_body',
          timeKey: 'two_minutes_ago',
          icon: Iconsax.shopping_cart,
          unread: true,
        ),
      ],
    ),
  ];
}

class HistoryFixtureData {
  HistoryFixtureData._();

  static const HistoryData data = HistoryData(
    completionRate: '98.2%',
    completionTargetKey: 'target_95',
    completionDelta: '+0.5%',
    weeklyRevenue: r'$12,450.00',
    analyticsRevenue: r'$1240.00',
    analyticsRevenueDelta: '+12.5%',
    analyticsCompletionDelta: '+0.5%',
    rating: '4.8',
    ratingSubtitleKey: 'based_on_128_reviews',
    revenuePoints: <HistoryChartPointModel>[
      HistoryChartPointModel(labelKey: 'mon', valueLabel: r'$1.2k', normalizedValue: 0.22),
    ],
    analyticsBars: <HistoryChartPointModel>[
      HistoryChartPointModel(labelKey: 'mon', valueLabel: r'$1.8k', normalizedValue: 0.66),
    ],
    ratings: <HistoryRatingBreakdownModel>[
      HistoryRatingBreakdownModel(labelKey: 'five_stars', value: 0.85, percent: '85%'),
    ],
    orders: <HistoryOrderModel>[
      HistoryOrderModel(
        idKey: 'history_order_1204',
        metaKey: 'history_order_1204_meta',
        amount: r'$124.50',
        icon: Iconsax.shopping_cart,
        status: HistoryOrderStatus.completed,
      ),
      HistoryOrderModel(
        idKey: 'history_order_1205',
        metaKey: 'history_order_1205_meta',
        amount: r'$156.00',
        icon: Iconsax.card,
        status: HistoryOrderStatus.completed,
      ),
      HistoryOrderModel(
        idKey: 'history_order_1206',
        metaKey: 'history_order_1206_meta',
        amount: r'$89.50',
        icon: Iconsax.truck_fast,
        status: HistoryOrderStatus.pending,
      ),
      HistoryOrderModel(
        idKey: 'history_order_1207',
        metaKey: 'history_order_1207_meta',
        amount: r'$204.00',
        icon: Iconsax.box,
        status: HistoryOrderStatus.cancelled,
      ),
      HistoryOrderModel(
        idKey: 'history_order_1208',
        metaKey: 'history_order_1208_meta',
        amount: r'$132.25',
        icon: Iconsax.gift,
        status: HistoryOrderStatus.pending,
      ),
    ],
  );
}

class PayoutFixtureData {
  PayoutFixtureData._();

  static const PayoutData data = PayoutData(
    totalBalance: r'$1,240.50',
    giftCredits: r'$350.00',
    netEarnings: r'$12,450.80',
    pendingPayouts: r'$1,205.00',
    availableForPayout: r'$1,205.00',
    balanceDeltaKey: 'payout_balance_delta',
    summaryMetrics: <PayoutSummaryMetricModel>[
      PayoutSummaryMetricModel(
        titleKey: 'total_earnings',
        amount: r'$12,450.80',
        subtitleKey: 'from_last_month',
      ),
    ],
    chartPoints: <PayoutChartPointModel>[PayoutChartPointModel(labelKey: 'mon', normalizedValue: 0.32)],
    earningsLedger: <EarningsLedgerModel>[],
    methods: <PayoutMethodModel>[
      PayoutMethodModel(
        id: 'method_chase',
        titleKey: 'chase_bank_personal',
        subtitleKey: 'ending_4291',
        bankNameKey: 'chase_bank',
        accountHolderName: 'Sylvia Bond',
        accountEnding: '4291',
        type: PayoutMethodType.bank,
        isPrimary: true,
        isVerified: true,
      ),
      PayoutMethodModel(
        id: 'method_boa',
        titleKey: 'bank_of_america',
        subtitleKey: 'ending_1234',
        bankNameKey: 'bank_of_america',
        accountHolderName: 'Sylvia Bond',
        accountEnding: '1234',
        type: PayoutMethodType.bank,
      ),
      PayoutMethodModel(
        id: 'method_wells',
        titleKey: 'wells_fargo',
        subtitleKey: 'ending_8888',
        bankNameKey: 'wells_fargo',
        accountHolderName: 'Sylvia Bond',
        accountEnding: '8888',
        type: PayoutMethodType.bank,
      ),
    ],
    history: <PayoutHistoryModel>[
      PayoutHistoryModel(
        idKey: 'txn_001234',
        titleKey: 'payout_to_bank',
        dateKey: 'oct_18_2023',
        amount: r'$2,450.00',
        status: PayoutStatus.completed,
      ),
      PayoutHistoryModel(
        idKey: 'txn_001235',
        titleKey: 'payout_to_bank',
        dateKey: 'oct_21_2023',
        amount: r'$850.00',
        status: PayoutStatus.pending,
      ),
      PayoutHistoryModel(
        idKey: 'txn_001236',
        titleKey: 'payout_to_bank',
        dateKey: 'oct_14_2023',
        amount: r'$1,200.00',
        status: PayoutStatus.failed,
      ),
      PayoutHistoryModel(
        idKey: 'txn_001237',
        titleKey: 'payout_to_bank',
        dateKey: 'march_1_2026',
        amount: r'$120',
        status: PayoutStatus.completed,
      ),
      PayoutHistoryModel(
        idKey: 'txn_001238',
        titleKey: 'payout_to_bank',
        dateKey: 'oct_22_2023',
        amount: r'$650.00',
        status: PayoutStatus.pending,
      ),
    ],
  );
}

class RatingsFixtureData {
  RatingsFixtureData._();

  static const RatingsData data = RatingsData(
    averageRating: '4.8',
    maxRating: '/ 5',
    reviewCountLabelKey: 'based_on_128_reviews',
    breakdown: <RatingBreakdownModel>[RatingBreakdownModel(stars: 5, value: 0.80, percent: '80%')],
    filterOptions: <ReviewFilterOptionModel>[
      ReviewFilterOptionModel(key: 'ALL', label: 'All', status: ReviewStatus.all),
    ],
    reviews: <ReviewModel>[
      ReviewModel(
        id: 'review_alex',
        customerNameKey: 'alex_r',
        dateKey: 'two_days_ago',
        bodyKey: 'alex_review_body',
        orderKey: 'order_88412',
        avatarInitials: 'AR',
        rating: 5,
        likes: 12,
        isNew: true,
        responseKey: 'alex_existing_response',
        chatThreadId: 'chat_john',
      ),
    ],
  );
}
