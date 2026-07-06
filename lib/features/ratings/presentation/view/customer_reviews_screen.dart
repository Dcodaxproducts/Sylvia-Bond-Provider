import 'package:sylvia_bond_provider/features/chat/presentation/view/customer_chat_screen.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/view/respond_to_review_screen.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/ratings_summary_card.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/review_card.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/review_filter_sheet.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/shared/ratings_route_scaffold.dart';
import 'package:sylvia_bond_provider/imports.dart';

class CustomerReviewsScreen extends StatelessWidget {
  const CustomerReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RatingsController>(
      autoRemove: false,
      builder: (RatingsController controller) {
        return RatingsRouteScaffold(
          screenKey: const ValueKey<String>('customer_reviews_screen'),
          titleKey: 'customer_reviews',
          padding: AppPadding.screen.copyWith(bottom: 28.sp),
          children: controller.isInitialLoading
              ? const <Widget>[
                  InitialLoadingSkeleton(
                    key: ValueKey<String>('ratings_initial_shimmer'),
                    showFilters: true,
                    cardCount: 4,
                  ),
                ]
              : <Widget>[
                  RatingsSummaryCard(data: controller.data),
                  SizedBox(height: 20.sp),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'latest_reviews'.tr,
                          style: context.font18.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      TextButton.icon(
                        key: const ValueKey<String>('reviews_filter_button'),
                        onPressed: ReviewFilterSheet.show,
                        iconAlignment: IconAlignment.end,
                        icon: Icon(Iconsax.filter, size: 16.sp),
                        label: Text(
                          'filter'.tr,
                          style: context.font12.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.sp),
                  if (controller.visibleReviews.isEmpty)
                    const EmptyStateWidget(
                      icon: Iconsax.star,
                      title: 'no_reviews_found',
                      subtitle: 'no_reviews_found_subtitle',
                    )
                  else
                    for (ReviewModel review in controller.visibleReviews) ...<Widget>[
                      ReviewCard(
                        review: review,
                        onReply: () => AppNav.push(RespondToReviewScreen(reviewId: review.id)),
                        onChat: () => AppNav.push(CustomerChatScreen(threadId: review.chatThreadId)),
                      ),
                      SizedBox(height: 14.sp),
                    ],
                  if (controller.hasMoreReviews)
                    Container(
                      width: double.infinity,
                      height: 54.sp,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: AppRadius.r16,
                      ),
                      child: TextButton(
                        key: const ValueKey<String>('load_more_reviews_button'),
                        onPressed: controller.isLoadingMore ? null : controller.loadMoreReviews,
                        child: controller.isLoadingMore
                            ? const Loading(size: 20)
                            : Text(
                                'load_more_reviews'.tr,
                                style: context.font16.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                      ),
                    ),
                ],
        );
      },
    );
  }
}
