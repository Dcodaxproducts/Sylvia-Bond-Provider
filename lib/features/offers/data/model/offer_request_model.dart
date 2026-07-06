import 'package:sylvia_bond_provider/features/offers/data/enum/offer_discount_type.dart';
import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';

class OfferRequestModel {
  final String? itemId;
  final String? title;
  final String? description;
  final OfferDiscountType? discountType;
  final double? discountValue;
  final String? startDate;
  final String? endDate;
  final String? eligibilityRules;
  final bool? isActive;
  final OfferStatus? status;
  final String? reason;

  const OfferRequestModel({
    this.itemId,
    this.title,
    this.description,
    this.discountType,
    this.discountValue,
    this.startDate,
    this.endDate,
    this.eligibilityRules,
    this.isActive,
    this.status,
    this.reason,
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (_hasValue(itemId)) 'itemId': itemId,
      if (_hasValue(title)) 'title': title,
      if (_hasValue(description)) 'description': description,
      if (discountType != null) 'discountType': discountType!.apiValue,
      if (discountValue != null) 'discountValue': discountValue,
      if (_hasValue(startDate)) 'startDate': startDate,
      if (_hasValue(endDate)) 'endDate': endDate,
      if (_hasValue(eligibilityRules)) 'eligibilityRules': eligibilityRules,
      if (isActive != null) 'isActive': isActive,
      if (status != null) 'status': status!.apiValue,
      if (_hasValue(reason)) 'reason': reason,
    };
  }

  static bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
