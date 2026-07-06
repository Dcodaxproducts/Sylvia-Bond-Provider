import 'package:flutter/material.dart';
import 'package:sylvia_bond_provider/core/design/app_radius.dart';
import 'package:sylvia_bond_provider/core/design/colors.dart';

CardThemeData cardTheme(AppColors colors) => CardThemeData(
  color: colors.card,
  shape: RoundedSuperellipseBorder(
    borderRadius: AppRadius.r14,
    side: BorderSide(color: colors.divider),
  ),
  elevation: 0,
  margin: EdgeInsets.zero,
);
