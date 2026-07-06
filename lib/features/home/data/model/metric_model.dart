import 'package:flutter/material.dart';

class HomeMetricModel {
  final String value;
  final String labelKey;
  final String? badgeText;
  final IconData icon;
  final Color color;

  const HomeMetricModel({
    required this.value,
    required this.labelKey,
    required this.icon,
    required this.color,
    this.badgeText,
  });
}
