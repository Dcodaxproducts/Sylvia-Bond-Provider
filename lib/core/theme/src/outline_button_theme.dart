import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/core/theme/src/text_theme.dart';

OutlinedButtonThemeData outlinedButtonThemeData(AppColors colors) => OutlinedButtonThemeData(
  style: ButtonStyle(
    elevation: WidgetStateProperty.all(0),
    minimumSize: WidgetStateProperty.all(Size(double.infinity, 63.sp)),
    shape: WidgetStateProperty.all(AppRadius.r16Shape),
    textStyle: WidgetStatePropertyAll(textTheme(colors).bodyLarge),
  ),
);
