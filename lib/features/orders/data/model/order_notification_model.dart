import 'package:flutter/material.dart';

class OrderNotificationModel {
  final String titleKey;
  final String bodyKey;
  final String timeKey;
  final IconData icon;
  final bool unread;

  const OrderNotificationModel({
    required this.titleKey,
    required this.bodyKey,
    required this.timeKey,
    required this.icon,
    required this.unread,
  });
}
