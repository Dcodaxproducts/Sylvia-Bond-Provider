import 'package:sylvia_bond_provider/imports.dart';

class LogoWidget extends StatelessWidget {
  final bool compact;

  const LogoWidget({this.compact = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: <Widget>[
          Image.asset(Images.logo, width: compact ? 42.sp : 54.sp, height: compact ? 42.sp : 54.sp),
          SizedBox(width: 10.sp),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'sylvia_bond_brand'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (compact ? context.font14 : context.font20).copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  'because_every_matters'.tr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.font10.copyWith(color: context.theme.hintColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
