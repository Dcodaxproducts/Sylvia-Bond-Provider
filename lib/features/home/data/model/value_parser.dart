import 'package:flutter/material.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';

int parseIntValue(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double parseDoubleValue(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String parseStringValue(dynamic value, String fallback) {
  if (value == null) return fallback;
  final String text = value.toString();
  return text.isEmpty ? fallback : text;
}

String parseAmountValue(dynamic value) {
  final double amount = parseDoubleValue(value);
  return '\$${amount.toStringAsFixed(2)}';
}

Color statusColorFor(String status) {
  return switch (status) {
    'paid' || 'completed' || 'delivered' => const Color(0xFF16A34A),
    'pending' || 'processing' => const Color(0xFFEA580C),
    'cancelled' || 'failed' => const Color(0xFFDC2626),
    _ => AppColors.primary,
  };
}
