import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';

class ReviewQueryModel {
  final int? page;
  final int? limit;
  final int? rating;
  final ReviewStatus status;
  final String? search;
  final String? sortBy;
  final String? sortOrder;

  const ReviewQueryModel({
    this.page,
    this.limit,
    this.rating,
    this.status = ReviewStatus.all,
    this.search,
    this.sortBy,
    this.sortOrder,
  });

  Map<String, String> toQueryParams() {
    final Map<String, String> params = <String, String>{};
    if (page != null) params['page'] = page.toString();
    if (limit != null) params['limit'] = limit.toString();
    if (rating != null) params['rating'] = rating.toString();
    if (status.hasResponse != null) params['hasResponse'] = status.hasResponse.toString();
    if (search != null && search!.isNotEmpty) params['search'] = search!;
    if (sortBy != null && sortBy!.isNotEmpty) params['sortBy'] = sortBy!;
    if (sortOrder != null && sortOrder!.isNotEmpty) params['sortOrder'] = sortOrder!;
    return params;
  }
}
