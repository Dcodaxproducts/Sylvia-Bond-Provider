import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/features/home/data/model/value_parser.dart';

class HomeRecentOrderModel {
  final String titleKey;
  final String metaKey;
  final String amount;
  final String statusKey;
  final String badgeLabel;
  final IconData thumbnailIcon;
  final Color statusColor;
  final Color accentColor;

  const HomeRecentOrderModel({
    required this.titleKey,
    required this.metaKey,
    required this.amount,
    required this.statusKey,
    required this.badgeLabel,
    required this.thumbnailIcon,
    required this.statusColor,
    required this.accentColor,
  });

  factory HomeRecentOrderModel.fromJson(Map<String, dynamic> json) {
    final String orderNumber = parseStringValue(
      json['orderNumber'] ?? json['orderNo'] ?? json['id'],
      'order',
    );
    final String itemName = parseStringValue(
      json['itemName'] ?? json['productName'] ?? json['title'] ?? json['name'],
      orderNumber,
    );
    final String status = parseStringValue(json['status'] ?? json['paymentStatus'], 'pending').toLowerCase();
    final String amount = parseAmountValue(json['amount'] ?? json['total'] ?? json['totalAmount']);
    final String createdAt = parseStringValue(json['createdAt'] ?? json['time'], '');
    final String itemCount = parseStringValue(json['itemCount'] ?? json['itemsCount'] ?? json['items'], '');
    final String meta = <String>[
      if (orderNumber.isNotEmpty) 'Order #$orderNumber',
      if (createdAt.isNotEmpty) createdAt,
      if (itemCount.isNotEmpty) '$itemCount items',
    ].join(' • ');

    return HomeRecentOrderModel(
      titleKey: itemName,
      metaKey: meta,
      amount: amount,
      statusKey: status,
      badgeLabel: itemName.isNotEmpty ? itemName.characters.first.toUpperCase() : 'O',
      thumbnailIcon: Iconsax.shopping_bag,
      statusColor: statusColorFor(status),
      accentColor: AppColors.primary,
    );
  }
}
