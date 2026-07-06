class InventoryQueryModel {
  final int page;
  final int limit;
  final String? search;
  final String? status;
  final String? categoryId;
  final String? sortBy;
  final String? sortOrder;

  const InventoryQueryModel({
    this.page = 1,
    this.limit = 20,
    this.search,
    this.status,
    this.categoryId,
    this.sortBy,
    this.sortOrder,
  });

  Map<String, String> toQueryParams() {
    return <String, String>{
      if (page != 1) 'page': page.toString(),
      'limit': limit.toString(),
      if (_hasValue(search)) 'search': search!.trim(),
      if (_hasValue(status)) 'status': status!,
      if (_hasValue(categoryId)) 'categoryId': categoryId!,
      if (_hasValue(sortBy)) 'sortBy': sortBy!,
      if (_hasValue(sortOrder)) 'sortOrder': sortOrder!,
    };
  }

  static bool _hasValue(String? value) => value != null && value.trim().isNotEmpty;
}
