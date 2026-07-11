class BusinessCategoryQueryModel {
  final bool lookup;
  final int? page;
  final int? limit;
  final String? search;
  final bool? isActive;

  const BusinessCategoryQueryModel({this.lookup = true, this.page, this.limit, this.search, this.isActive});

  Map<String, String> toQueryParams() {
    return <String, String>{
      'lookup': lookup.toString(),
      if (page != null) 'page': page.toString(),
      if (limit != null) 'limit': limit.toString(),
      if (search != null && search!.trim().isNotEmpty) 'search': search!.trim(),
      if (isActive != null) 'isActive': isActive.toString(),
    };
  }
}
