class CreateItemRequestModel {
  final String name;
  final String? description;
  final String? shortDescription;
  final double price;
  final String? currency;
  final String categoryId;
  final List<String> imageUrls;
  final List<Map<String, dynamic>> variants;

  const CreateItemRequestModel({
    required this.name,
    this.description,
    this.shortDescription,
    required this.price,
    this.currency,
    required this.categoryId,
    this.imageUrls = const <String>[],
    this.variants = const <Map<String, dynamic>>[],
  });

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name.trim(),
      if (_hasValue(description)) 'description': description!.trim(),
      if (_hasValue(shortDescription)) 'shortDescription': shortDescription!.trim(),
      'price': price,
      if (_hasValue(currency)) 'currency': currency!.trim(),
      'categoryId': categoryId.trim(),
      if (imageUrls.isNotEmpty) 'imageUrls': imageUrls,
      if (variants.isNotEmpty) 'variants': variants,
    };
  }

  static bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
