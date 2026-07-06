import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/domain/service/ratings_service.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RatingsController extends GetxController implements GetxService {
  static RatingsController get find => Get.find<RatingsController>();

  final RatingsService ratingsService;

  RatingsController({required this.ratingsService});

  RatingsData _data = RatingsData.empty();
  RatingsData get data => _data;

  ReviewStatus _selectedFilter = ReviewStatus.all;
  ReviewStatus get selectedFilter => _selectedFilter;

  ReviewQueryModel _currentQuery = const ReviewQueryModel(page: 1, limit: 10);
  ReviewQueryModel get currentQuery => _currentQuery;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _hasLoaded = false;
  bool get hasLoaded => _hasLoaded;

  bool get isInitialLoading => _isLoading && !_hasLoaded;

  bool get hasMoreReviews => _data.hasMoreReviews;

  bool _isSavingResponse = false;
  bool get isSavingResponse => _isSavingResponse;

  final Map<String, String> _localReplies = <String, String>{};
  Map<String, String> get localReplies => Map<String, String>.unmodifiable(_localReplies);

  List<ReviewModel> get visibleReviews {
    if (_selectedFilter == ReviewStatus.all) {
      return _data.reviews;
    }

    return _data.reviews
        .where((ReviewModel review) => review.status == _selectedFilter)
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    loadRatings();
  }

  Future<void> loadRatings({ReviewQueryModel query = const ReviewQueryModel(page: 1, limit: 10)}) async {
    _currentQuery = query;
    _selectedFilter = query.status;
    _isLoading = true;
    update();

    try {
      _data = await ratingsService.getRatingsData(query: query);
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      update();
    }
  }

  Future<void> selectFilter(ReviewStatus status) async {
    if (_selectedFilter == status) {
      return;
    }

    _selectedFilter = status;
    update();
    await loadRatings(
      query: ReviewQueryModel(
        page: 1,
        limit: _currentQuery.limit ?? 10,
        status: status,
        rating: _currentQuery.rating,
        search: _currentQuery.search,
        sortBy: _currentQuery.sortBy,
        sortOrder: _currentQuery.sortOrder,
      ),
    );
  }

  Future<void> loadMoreReviews() async {
    if (_isLoadingMore || !hasMoreReviews) {
      return;
    }

    _isLoadingMore = true;
    update();

    final ReviewQueryModel nextQuery = ReviewQueryModel(
      page: _data.page + 1,
      limit: _currentQuery.limit ?? 10,
      status: _selectedFilter,
      rating: _currentQuery.rating,
      search: _currentQuery.search,
      sortBy: _currentQuery.sortBy,
      sortOrder: _currentQuery.sortOrder,
    );
    final RatingsData nextData = await ratingsService.getRatingsData(query: nextQuery);

    _currentQuery = nextQuery;
    _data = nextData.copyWith(reviews: <ReviewModel>[..._data.reviews, ...nextData.reviews]);
    _isLoadingMore = false;
    update();
  }

  ReviewModel? reviewById(String id) {
    return _data.reviews.firstWhereOrNull((ReviewModel review) => review.id == id);
  }

  Future<bool> saveReply(String reviewId, String reply) async {
    final String trimmedReply = reply.trim();
    if (trimmedReply.isEmpty) {
      return false;
    }

    _isSavingResponse = true;
    update();

    final ReviewModel? currentReview = reviewById(reviewId);
    if (currentReview == null) {
      _isSavingResponse = false;
      update();
      return false;
    }
    final ReviewModel? review = currentReview.responseKey == null
        ? await ratingsService.createResponse(
            id: reviewId,
            request: ReviewResponseRequestModel(body: trimmedReply),
          )
        : await ratingsService.updateResponse(
            id: reviewId,
            request: ReviewResponseRequestModel(body: trimmedReply),
          );

    _isSavingResponse = false;
    if (review == null) {
      update();
      return false;
    }

    _localReplies[reviewId] = trimmedReply;
    _replaceReview(review.copyWith(responseKey: trimmedReply, isNew: false));
    update();
    return true;
  }

  String? replyFor(String reviewId) => _localReplies[reviewId];

  Future<bool> deleteReply(String reviewId) async {
    _isSavingResponse = true;
    update();

    final bool deleted = await ratingsService.deleteResponse(reviewId);

    _isSavingResponse = false;
    if (!deleted) {
      update();
      return false;
    }

    _localReplies.remove(reviewId);
    final ReviewModel? review = reviewById(reviewId);
    if (review != null) {
      _replaceReview(review.copyWith(isNew: true, responseKey: null));
    }
    update();
    return true;
  }

  void _replaceReview(ReviewModel review) {
    _data = _data.copyWith(
      reviews: _data.reviews
          .map((ReviewModel item) => item.id == review.id ? review : item)
          .toList(growable: false),
    );
  }
}
