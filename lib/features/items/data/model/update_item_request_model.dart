import 'package:sylvia_bond_provider/features/items/data/enum/item_availability.dart';

class UpdateItemRequestModel {
  final String? name;
  final String? description;
  final String? shortDescription;
  final double? price;
  final String? currency;
  final String? categoryId;
  final List<String> imageUrls;
  final ItemAvailability? status;
  final bool? isAvailable;
  final String? reason;
  final bool? replaceVariants;
  final List<Map<String, dynamic>> variants;

  const UpdateItemRequestModel({
    this.name,
    this.description,
    this.shortDescription,
    this.price,
    this.currency,
    this.categoryId,
    this.imageUrls = const <String>[],
    this.status,
    this.isAvailable,
    this.reason,
    this.replaceVariants,
    this.variants = const <Map<String, dynamic>>[],
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (_hasValue(name)) 'name': name!.trim(),
      if (_hasValue(description)) 'description': description!.trim(),
      if (_hasValue(shortDescription)) 'shortDescription': shortDescription!.trim(),
      if (price != null) 'price': price,
      if (_hasValue(currency)) 'currency': currency!.trim(),
      if (_hasValue(categoryId)) 'categoryId': categoryId!.trim(),
      if (imageUrls.isNotEmpty) 'imageUrls': imageUrls,
      if (status != null) 'status': status!.apiValue,
      if (isAvailable != null) 'isAvailable': isAvailable,
      if (_hasValue(reason)) 'reason': reason!.trim(),
      if (replaceVariants != null) 'replaceVariants': replaceVariants,
      if (variants.isNotEmpty) 'variants': variants,
    };
  }

  static bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
