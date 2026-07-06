import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';
import 'package:sylvia_bond_provider/imports.dart';

class InventoryItemModel {
  final String id;
  final String titleKey;
  final String name;
  final String description;
  final String shortDescription;
  final double priceValue;
  final String price;
  final String currency;
  final String categoryId;
  final String categoryName;
  final String stockKey;
  final String imageAsset;
  final String? imageUrl;
  final List<String> imageUrls;
  final Color accentColor;
  final ItemAvailability availability;
  final bool isAvailable;

  const InventoryItemModel({
    required this.id,
    required this.titleKey,
    this.name = '',
    this.description = '',
    this.shortDescription = '',
    this.priceValue = 0,
    required this.price,
    this.currency = '',
    this.categoryId = '',
    this.categoryName = '',
    required this.stockKey,
    required this.imageAsset,
    this.imageUrl,
    this.imageUrls = const <String>[],
    required this.accentColor,
    required this.availability,
    this.isAvailable = true,
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    final List<String> parsedImageUrls = _parseStringList(json['imageUrls']);
    final dynamic category = json['category'];
    final String name = _parseString(json['name'], 'untitled_item');
    final String currency = _parseString(json['currency'], r'$');
    final double priceValue = _parseDouble(json['price']);
    final String categoryId = category is Map<String, dynamic>
        ? _parseString(json['categoryId'] ?? category['id'], '')
        : _parseString(json['categoryId'], '');
    final String categoryName = category is Map<String, dynamic>
        ? _parseString(category['name'], 'uncategorized')
        : _parseString(json['categoryName'], 'uncategorized');
    final bool parsedIsAvailable = _parseBool(json['isAvailable'], true);

    return InventoryItemModel(
      id: _parseString(json['id'], name),
      titleKey: name,
      name: name,
      description: _parseString(json['description'], ''),
      shortDescription: _parseString(json['shortDescription'], ''),
      priceValue: priceValue,
      price: '$currency ${priceValue.toStringAsFixed(2)}',
      currency: currency,
      categoryId: categoryId,
      categoryName: categoryName,
      stockKey: categoryName,
      imageAsset: Images.giftIcon,
      imageUrl: parsedImageUrls.isEmpty ? null : parsedImageUrls.first,
      imageUrls: parsedImageUrls,
      accentColor: AppColors.primary,
      availability: _parseAvailability(status: json['status'], isAvailable: json['isAvailable']),
      isAvailable: parsedIsAvailable,
    );
  }

  InventoryItemModel copyWith({
    String? id,
    String? titleKey,
    String? name,
    String? description,
    String? shortDescription,
    double? priceValue,
    String? price,
    String? currency,
    String? categoryId,
    String? categoryName,
    String? stockKey,
    String? imageAsset,
    String? imageUrl,
    List<String>? imageUrls,
    Color? accentColor,
    ItemAvailability? availability,
    bool? isAvailable,
  }) {
    return InventoryItemModel(
      id: id ?? this.id,
      titleKey: titleKey ?? this.titleKey,
      name: name ?? this.name,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      priceValue: priceValue ?? this.priceValue,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      stockKey: stockKey ?? this.stockKey,
      imageAsset: imageAsset ?? this.imageAsset,
      imageUrl: imageUrl ?? this.imageUrl,
      imageUrls: imageUrls ?? this.imageUrls,
      accentColor: accentColor ?? this.accentColor,
      availability: availability ?? this.availability,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  static String _parseString(dynamic value, String fallback) {
    if (value == null) return fallback;
    final String text = value.toString();
    return text.trim().isEmpty ? fallback : text;
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    final String text = value.toString();
    return text.trim().isEmpty ? null : text;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _parseBool(dynamic value, bool fallback) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return fallback;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is! List<dynamic>) return const <String>[];
    return value
        .map(_parseNullableString)
        .whereType<String>()
        .where((String item) => item.trim().isNotEmpty)
        .toList(growable: false);
  }

  static ItemAvailability _parseAvailability({dynamic status, dynamic isAvailable}) {
    final String normalizedStatus = _parseNullableString(status)?.toUpperCase() ?? '';
    for (final ItemAvailability availability in ItemAvailability.values) {
      if (availability.apiValue == normalizedStatus) return availability;
    }
    if (isAvailable is bool && !isAvailable) return ItemAvailability.inactive;
    return ItemAvailability.active;
  }
}
