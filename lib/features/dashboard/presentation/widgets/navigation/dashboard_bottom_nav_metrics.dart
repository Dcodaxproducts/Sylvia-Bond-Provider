import 'package:sylvia_bond_provider/imports.dart';

class DashboardBottomNavMetrics {
  DashboardBottomNavMetrics._();

  static double get height => 70.sp;
  static double get topMargin => 12.sp;

  static double bottomMargin(BuildContext context) {
    final EdgeInsets safePadding = MediaQuery.paddingOf(context);
    return safePadding.bottom > 0 ? 20.sp : 12.sp;
  }

  static EdgeInsets margin(BuildContext context) {
    return EdgeInsets.only(left: 20.sp, top: topMargin, right: 20.sp, bottom: bottomMargin(context));
  }

  static double contentBottomPadding(BuildContext context) {
    return height + topMargin + bottomMargin(context) + 38.sp;
  }

  static double fabBottomPadding(BuildContext context) {
    return height + bottomMargin(context) + 8.sp;
  }
}
