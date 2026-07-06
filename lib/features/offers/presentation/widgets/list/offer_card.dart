import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/list/offer_status_badge.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OfferCard extends StatelessWidget {
  final OfferModel offer;
  final VoidCallback onTap;

  const OfferCard({required this.offer, required this.onTap, super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey<String>('offer_card_${offer.titleKey}'),
      borderRadius: AppRadius.r16,
      onTap: onTap,
      child: Container(
        padding: AppPadding.card,
        decoration: BoxDecoration(
          color: context.theme.cardColor,
          borderRadius: AppRadius.r16,
          border: Border.all(color: context.theme.dividerColor),
        ),
        child: Column(
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      OfferStatusBadge(status: offer.status),
                      SizedBox(height: 12.sp),
                      Text(
                        offer.titleKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font16.copyWith(fontWeight: FontWeight.w600),
                      ),
                      SizedBox(height: 6.sp),
                      Text(
                        offer.descriptionKey.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.font12.copyWith(color: context.theme.hintColor),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.sp),
                Container(
                  width: 58.sp,
                  height: 58.sp,
                  padding: AppPadding.p8,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.10),
                    borderRadius: AppRadius.r16,
                  ),
                  child: AppImage(
                    url: offer.imageUrl,
                    asset: offer.imageUrl == null ? offer.imageAsset : null,
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.sp),
            Divider(height: 1.sp, color: context.theme.dividerColor.withValues(alpha: 0.50)),
            SizedBox(height: 10.sp),
            Row(
              children: <Widget>[
                Icon(Iconsax.clock, size: 15.sp, color: context.theme.hintColor),
                SizedBox(width: 6.sp),
                Expanded(
                  child: Text(
                    offer.timingKey.tr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.font12.copyWith(color: context.theme.hintColor),
                  ),
                ),
                Text(
                  offer.actionKey.tr,
                  style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
