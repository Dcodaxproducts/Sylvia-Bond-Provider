import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

enum DashboardNavDestination { home, items, orders, offers, settings }

class DashboardNavItemModel {
  final String labelKey;
  final String titleKey;
  final String subtitleKey;
  final IconData icon;
  final DashboardNavDestination destination;

  const DashboardNavItemModel({
    required this.labelKey,
    required this.titleKey,
    required this.subtitleKey,
    required this.icon,
    required this.destination,
  });
}

class DashboardData {
  DashboardData._();

  static const List<DashboardNavItemModel> navItems = <DashboardNavItemModel>[
    DashboardNavItemModel(
      labelKey: 'nav_dashboard',
      titleKey: 'operational_summary',
      subtitleKey: 'dashboard_live_statistics',
      icon: Iconsax.home_2,
      destination: DashboardNavDestination.home,
    ),
    DashboardNavItemModel(
      labelKey: 'items',
      titleKey: 'items',
      subtitleKey: 'items_subtitle',
      icon: Iconsax.briefcase,
      destination: DashboardNavDestination.items,
    ),
    DashboardNavItemModel(
      labelKey: 'orders',
      titleKey: 'orders',
      subtitleKey: 'orders_subtitle',
      icon: Iconsax.shopping_cart,
      destination: DashboardNavDestination.orders,
    ),
    DashboardNavItemModel(
      labelKey: 'offers',
      titleKey: 'offers',
      subtitleKey: 'offers_subtitle',
      icon: Iconsax.discount_shape,
      destination: DashboardNavDestination.offers,
    ),
    DashboardNavItemModel(
      labelKey: 'settings',
      titleKey: 'settings',
      subtitleKey: 'settings_subtitle',
      icon: Iconsax.setting_2,
      destination: DashboardNavDestination.settings,
    ),
  ];
}
