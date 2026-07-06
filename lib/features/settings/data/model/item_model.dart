import 'package:flutter/widgets.dart';

class ItemModel {
  final String id;
  final String titleKey;
  final String subtitleKey;
  final IconData icon;

  const ItemModel({required this.id, required this.titleKey, required this.subtitleKey, required this.icon});
}
