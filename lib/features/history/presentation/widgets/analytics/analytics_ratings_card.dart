import 'package:sylvia_bond_provider/features/history/data/model/models.dart';
import 'package:sylvia_bond_provider/imports.dart';

class AnalyticsRatingsCard extends StatelessWidget {
  final HistoryData data;

  const AnalyticsRatingsCard({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.p16,
      decoration: BoxDecoration(
        color: context.theme.cardColor,
        borderRadius: AppRadius.r12,
        border: Border.all(color: context.theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'ratings_summary'.tr,
            style: context.font14.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
          SizedBox(height: 20.sp),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 104.sp,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(data.rating, style: context.font26.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.sp),
                    Text(
                      '★★★★★',
                      style: context.font12.copyWith(
                        color: const Color(0xFFFFC107),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      data.ratingSubtitleKey.tr,
                      style: context.font10.copyWith(
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  children: <Widget>[
                    for (HistoryRatingBreakdownModel rating in data.ratings) ...<Widget>[
                      _RatingBreakdownRow(rating: rating),
                      if (rating != data.ratings.last) SizedBox(height: 9.sp),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RatingBreakdownRow extends StatelessWidget {
  final HistoryRatingBreakdownModel rating;

  const _RatingBreakdownRow({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 46.sp,
          child: Text(
            rating.labelKey.tr,
            style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: AppRadius.r100,
            child: LinearProgressIndicator(
              value: rating.value,
              minHeight: 6.sp,
              backgroundColor: context.theme.dividerColor.withValues(alpha: 0.70),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
        SizedBox(width: 8.sp),
        SizedBox(
          width: 28.sp,
          child: Text(
            rating.percent,
            textAlign: TextAlign.end,
            style: context.font10.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
  }
}
