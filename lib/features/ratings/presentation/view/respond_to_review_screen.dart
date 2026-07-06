import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/review_response_form.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/shared/ratings_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RespondToReviewScreen extends StatelessWidget {
  final String reviewId;

  const RespondToReviewScreen({required this.reviewId, super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RatingsController>(
      autoRemove: false,
      builder: (RatingsController controller) {
        if (controller.isInitialLoading) {
          return const RatingsRouteScaffold(
            screenKey: ValueKey<String>('respond_review_initial_shimmer'),
            titleKey: 'respond_to_review',
            children: <Widget>[InitialLoadingSkeleton(cardCount: 2)],
          );
        }

        final ReviewModel? review = controller.reviewById(reviewId);
        if (review == null) {
          return RatingsRouteScaffold(
            screenKey: const ValueKey<String>('respond_to_review_screen'),
            titleKey: 'respond_to_review',
            children: <Widget>[
              ErrorStateWidget(message: 'review_not_found', onRetry: () => controller.loadRatings()),
            ],
          );
        }
        return RatingsRouteScaffold(
          screenKey: const ValueKey<String>('respond_to_review_screen'),
          titleKey: 'respond_to_review',
          children: <Widget>[ReviewResponseForm(review: review)],
        );
      },
    );
  }
}
