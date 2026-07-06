class ItemCategoryModel {
  final String id;
  final String name;
  final String slug;
  final String imageUrl;
  final String iconUrl;
  final bool isActive;

  const ItemCategoryModel({
    required this.id,
    required this.name,
    this.slug = '',
    this.imageUrl = '',
    this.iconUrl = '',
    this.isActive = true,
  });

  factory ItemCategoryModel.fromJson(Map<String, dynamic> json) {
    return ItemCategoryModel(
      id: _parseString(json['id']),
      name: _parseString(json['name']),
      slug: _parseString(json['slug']),
      imageUrl: _parseString(json['imageUrl'] ?? json['image']),
      iconUrl: _parseString(json['iconUrl'] ?? json['icon']),
      isActive: _parseBool(json['isActive']),
    );
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    final String text = value.toString();
    return text.trim();
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return true;
  }
}
