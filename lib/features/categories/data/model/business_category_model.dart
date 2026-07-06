class BusinessCategoryModel {
  final String id;
  final String name;
  final String slug;
  final String description;
  final String iconKey;
  final int sortOrder;
  final bool isActive;

  const BusinessCategoryModel({
    required this.id,
    required this.name,
    this.slug = '',
    this.description = '',
    this.iconKey = '',
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory BusinessCategoryModel.fromJson(Map<String, dynamic> json) {
    return BusinessCategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      iconKey: json['iconKey']?.toString() ?? '',
      sortOrder: _readInt(json['sortOrder']),
      isActive: _readBool(json['isActive']),
    );
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _readBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return true;
  }
}
