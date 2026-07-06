import 'package:sylvia_bond_provider/features/ratings/data/model/models.dart';
import 'package:sylvia_bond_provider/features/ratings/presentation/widgets/reviews/rating_stars.dart';
import 'package:sylvia_bond_provider/imports.dart';

class RatingsSummaryCard extends StatelessWidget {
  final RatingsData data;

  const RatingsSummaryCard({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('ratings_summary_card'),
      padding: AppPadding.p24,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r16,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(data.averageRating, style: context.font30.copyWith(fontWeight: FontWeight.w600)),
              SizedBox(width: 6.sp),
              Padding(
                padding: EdgeInsets.only(bottom: 4.sp),
                child: Text(
                  data.maxRating,
                  style: context.font16.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.sp),
          const RatingStars(rating: 5, size: 20),
          SizedBox(height: 8.sp),
          Text(
            data.reviewCountLabelKey.tr,
            style: context.font12.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 24.sp),
          for (RatingBreakdownModel item in data.breakdown) ...<Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 18.sp,
                  child: Text(item.stars.toString(), style: context.font12),
                ),
                SizedBox(width: 8.sp),
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadius.r100,
                    child: LinearProgressIndicator(
                      minHeight: 6.sp,
                      value: item.value,
                      backgroundColor: context.theme.dividerColor,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                ),
                SizedBox(width: 12.sp),
                SizedBox(
                  width: 34.sp,
                  child: Text(
                    item.percent,
                    textAlign: TextAlign.end,
                    style: context.font12.copyWith(color: context.theme.hintColor),
                  ),
                ),
              ],
            ),
            if (item != data.breakdown.last) SizedBox(height: 12.sp),
          ],
        ],
      ),
    );
  }
}
