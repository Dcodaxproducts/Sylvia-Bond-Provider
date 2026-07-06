import 'package:sylvia_bond_provider/core/utils/images.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_discount_type.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';

class OfferModel {
  final String id;
  final String? itemId;
  final String itemName;
  final String titleKey;
  final String descriptionKey;
  final String timingKey;
  final String actionKey;
  final String imageAsset;
  final String? imageUrl;
  final OfferDiscountType? discountType;
  final double? discountValue;
  final DateTime? startDate;
  final DateTime? endDate;
  final String eligibilityRules;
  final bool? isActive;
  final OfferStatus status;

  const OfferModel({
    required this.id,
    this.itemId,
    this.itemName = '',
    required this.titleKey,
    required this.descriptionKey,
    required this.timingKey,
    required this.actionKey,
    required this.imageAsset,
    this.imageUrl,
    this.discountType,
    this.discountValue,
    this.startDate,
    this.endDate,
    this.eligibilityRules = '',
    this.isActive,
    required this.status,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final OfferStatus status = _parseStatus(status: json['status'], isActive: json['isActive']);
    final dynamic item = json['item'];
    final List<dynamic> imageUrls = item is Map<String, dynamic> && item['imageUrls'] is List<dynamic>
        ? item['imageUrls'] as List<dynamic>
        : const <dynamic>[];
    final String? itemId = item is Map<String, dynamic>
        ? _parseNullableString(json['itemId'] ?? item['id'])
        : _parseNullableString(json['itemId']);
    final String itemName = item is Map<String, dynamic>
        ? _parseString(item['name'], '')
        : _parseString(json['itemName'], '');

    return OfferModel(
      id: _parseString(json['id'], _parseString(json['title'], 'offer')),
      itemId: itemId,
      itemName: itemName,
      titleKey: _parseString(json['title'], 'untitled_offer'),
      descriptionKey: _parseString(json['description'], 'offer_description_unavailable'),
      timingKey: _timingKey(status: status, startDate: json['startDate'], endDate: json['endDate']),
      actionKey: status == OfferStatus.active ? 'manage' : 'edit',
      imageAsset: Images.giftIcon,
      imageUrl: imageUrls.isEmpty ? null : _parseNullableString(imageUrls.first),
      discountType: _parseDiscountType(json['discountType']),
      discountValue: _parseDouble(json['discountValue']),
      startDate: _parseDate(json['startDate']),
      endDate: _parseDate(json['endDate']),
      eligibilityRules: _parseString(json['eligibilityRules'], ''),
      isActive: _parseBool(json['isActive']),
      status: status,
    );
  }

  OfferModel copyWith({
    String? id,
    String? itemId,
    String? itemName,
    String? titleKey,
    String? descriptionKey,
    String? timingKey,
    String? actionKey,
    String? imageAsset,
    String? imageUrl,
    OfferDiscountType? discountType,
    double? discountValue,
    DateTime? startDate,
    DateTime? endDate,
    String? eligibilityRules,
    bool? isActive,
    OfferStatus? status,
  }) {
    return OfferModel(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      itemName: itemName ?? this.itemName,
      titleKey: titleKey ?? this.titleKey,
      descriptionKey: descriptionKey ?? this.descriptionKey,
      timingKey: timingKey ?? this.timingKey,
      actionKey: actionKey ?? this.actionKey,
      imageAsset: imageAsset ?? this.imageAsset,
      imageUrl: imageUrl ?? this.imageUrl,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      eligibilityRules: eligibilityRules ?? this.eligibilityRules,
      isActive: isActive ?? this.isActive,
      status: status ?? this.status,
    );
  }

  static String _timingKey({required OfferStatus status, dynamic startDate, dynamic endDate}) {
    final String? date = status == OfferStatus.scheduled
        ? _parseNullableString(startDate)
        : _parseNullableString(endDate);
    if (date == null) return status == OfferStatus.scheduled ? 'scheduled' : 'ongoing';
    return status == OfferStatus.scheduled ? 'starts $date' : 'ends $date';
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

  static double? _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  static DateTime? _parseDate(dynamic value) {
    final String? date = _parseNullableString(value);
    if (date == null) return null;
    return DateTime.tryParse(date);
  }

  static bool? _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return null;
  }

  static OfferDiscountType? _parseDiscountType(dynamic value) {
    final String normalizedType = _parseNullableString(value)?.toUpperCase() ?? '';
    for (final OfferDiscountType discountType in OfferDiscountType.values) {
      if (discountType.apiValue == normalizedType) return discountType;
    }
    return null;
  }

  static OfferStatus _parseStatus({dynamic status, dynamic isActive}) {
    final String normalizedStatus = _parseNullableString(status)?.toUpperCase() ?? '';
    for (final OfferStatus offerStatus in OfferStatus.values) {
      if (offerStatus.apiValue == normalizedStatus) return offerStatus;
    }
    if (isActive is bool && !isActive) return OfferStatus.inactive;
    return OfferStatus.active;
  }
}
