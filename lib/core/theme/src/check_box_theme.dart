import 'package:sylvia_bond_provider/imports.dart';

CheckboxThemeData checkboxTheme(AppColors colors) => CheckboxThemeData(
  side: BorderSide(color: colors.divider, width: 2.sp),
  checkColor: MaterialStateProperty.all(Colors.white),
  fillColor: MaterialStateProperty.resolveWith<Color>(
    (states) => states.contains(MaterialState.selected) ? AppColors.primary : AppColors.transparent,
  ),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.sp)),
  visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
);
