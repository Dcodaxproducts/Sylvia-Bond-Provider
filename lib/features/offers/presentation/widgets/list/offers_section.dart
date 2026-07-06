import 'package:sylvia_bond_provider/features/offers/data/model/models.dart';
import 'package:sylvia_bond_provider/features/offers/presentation/widgets/list/offer_card.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OffersSection extends StatelessWidget {
  final String titleKey;
  final String? actionKey;
  final List<OfferModel> offers;
  final ValueChanged<String> onOfferTap;

  const OffersSection({
    required this.titleKey,
    required this.offers,
    required this.onOfferTap,
    this.actionKey,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                titleKey.tr,
                style: context.font16.copyWith(color: context.theme.hintColor, fontWeight: FontWeight.w600),
              ),
            ),
            if (actionKey != null)
              Text(
                actionKey!.tr,
                style: context.font12.copyWith(color: AppColors.primary, fontWeight: FontWeight.w500),
              ),
          ],
        ),
        SizedBox(height: 14.sp),
        for (OfferModel offer in offers) ...<Widget>[
          OfferCard(offer: offer, onTap: () => onOfferTap(offer.id)),
          SizedBox(height: 12.sp),
        ],
      ],
    );
  }
}
