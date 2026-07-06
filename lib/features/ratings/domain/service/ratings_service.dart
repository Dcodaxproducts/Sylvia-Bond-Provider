import '../../data/model/models.dart';

abstract class RatingsService {
  Future<RatingsData> getRatingsData({ReviewQueryModel query = const ReviewQueryModel(limit: 10)});

  Future<ReviewModel?> getReviewDetails(String id);

  Future<ReviewModel?> createResponse({required String id, required ReviewResponseRequestModel request});

  Future<ReviewModel?> updateResponse({required String id, required ReviewResponseRequestModel request});

  Future<bool> deleteResponse(String id);
}
