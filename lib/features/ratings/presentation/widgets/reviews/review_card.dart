import 'package:sylvia_bond_provider/features/ratings/data/enum/review_status.dart';
import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/controller/ratings_controller.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/inline_review_reply_composer.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/rating_stars.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/review_customer_avatar.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/review_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class ReviewCard extends StatelessWidget {
  final ReviewModel review;
  final VoidCallback onReply;
  final VoidCallback onChat;

  const ReviewCard({required this.review, required this.onReply, required this.onChat, super.key});

  @override
  Widget build(BuildContext context) {
    final String? savedReply = RatingsController.find.replyFor(review.id);
    final String? visibleResponse = savedReply ?? review.responseKey?.tr;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 18.sp),
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              InkWell(
                key: ValueKey<String>('review_chat_${review.id}'),
                onTap: onChat,
                customBorder: const CircleBorder(),
                child: ReviewCustomerAvatar(initials: review.avatarInitials, radius: 18),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            review.customerNameKey.tr,
                            style: context.font14.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                        if (review.isNew) const ReviewStatusBadge(status: ReviewStatus.newReview),
                      ],
                    ),
                    SizedBox(height: 3.sp),
                    Text(
                      review.dateKey.tr,
                      style: context.font12.copyWith(
                        color: context.theme.hintColor,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.sp),
              RatingStars(rating: review.rating, size: 14),
            ],
          ),
          SizedBox(height: 14.sp),
          Text(
            review.bodyKey.tr,
            style: context.font12.copyWith(
              color: context.theme.hintColor,
              fontWeight: FontWeight.w300,
              height: 1.45,
            ),
          ),
          SizedBox(height: 14.sp),
          Divider(color: context.theme.dividerColor, height: 1.sp),
          SizedBox(height: 10.sp),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  review.orderKey.tr,
                  style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ),
              Icon(Iconsax.like_1, size: 16.sp, color: context.theme.hintColor),
              SizedBox(width: 4.sp),
              Text(review.likes.toString(), style: context.font12.copyWith(color: context.theme.hintColor)),
              SizedBox(width: 12.sp),
              _ReviewTextAction(
                key: ValueKey<String>('review_reply_${review.id}'),
                icon: Iconsax.undo,
                labelKey: 'reply',
                onTap: onReply,
              ),
            ],
          ),
          if (visibleResponse != null && visibleResponse.trim().isNotEmpty) ...<Widget>[
            SizedBox(height: 12.sp),
            InlineReviewReplyComposer(reviewId: review.id, initialText: visibleResponse),
          ],
        ],
      ),
    );
  }
}

class _ReviewTextAction extends StatelessWidget {
  final IconData icon;
  final String labelKey;
  final VoidCallback onTap;

  const _ReviewTextAction({required this.icon, required this.labelKey, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.r8,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.sp, vertical: 3.sp),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16.sp, color: context.theme.hintColor),
            SizedBox(width: 3.sp),
            Text(
              labelKey.tr,
              style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
