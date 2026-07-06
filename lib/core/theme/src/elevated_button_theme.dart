import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';
import 'package:sylvia_bond_provider/core/theme/src/text_theme.dart';

ElevatedButtonThemeData elevatedButtonThemeData(AppColors colors) => ElevatedButtonThemeData(
  style: ButtonStyle(
    elevation: WidgetStateProperty.all(0),
    minimumSize: WidgetStateProperty.all(Size(double.infinity, 64.sp)),
    shape: WidgetStateProperty.all(AppRadius.r16Shape),
    backgroundColor: const WidgetStatePropertyAll(AppColors.primary),
    foregroundColor: const WidgetStatePropertyAll(Colors.white),
    textStyle: WidgetStatePropertyAll(textTheme(colors).bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
  ),
);
