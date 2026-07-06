import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';

AppBarTheme appBarTheme(AppColors colors) => AppBarTheme(
  elevation: 0,
  scrolledUnderElevation: 0,
  titleSpacing: 16.sp,
  backgroundColor: colors.background,
  surfaceTintColor: colors.background,
  shadowColor: colors.background,
  titleTextStyle: TextStyle(
    color: colors.text,
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    fontFamily: 'Poppins',
  ),
  centerTitle: false,
  iconTheme: IconThemeData(color: colors.text, size: 24.sp),
);
