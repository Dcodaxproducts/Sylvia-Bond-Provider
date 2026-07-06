import 'package:sylvia_bond_provider/features/offers/data/enum/offer_status.dart';
import 'package:sylvia_bond_provider/imports.dart';

class OfferStatusBadge extends StatelessWidget {
  final OfferStatus status;

  const OfferStatusBadge({required this.status, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
      decoration: BoxDecoration(color: status.backgroundColor, borderRadius: AppRadius.r100),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5.sp,
            height: 5.sp,
            decoration: BoxDecoration(color: status.foregroundColor, shape: BoxShape.circle),
          ),
          SizedBox(width: 5.sp),
          Text(
            status.labelKey.tr,
            style: context.font10.copyWith(color: status.foregroundColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
