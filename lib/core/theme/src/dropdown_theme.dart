import 'package:sylvia_bond_provider/imports.dart';
import 'package:sylvia_bond_provider/core/theme/src/input_decoration_theme.dart';

DropdownMenuThemeData dropdownMenuTheme(AppColors colors) => DropdownMenuThemeData(
  inputDecorationTheme: inputDecorationTheme(colors),
  textStyle: TextStyle(fontSize: 14.sp, color: colors.hint, fontFamily: 'Poppins'),
  menuStyle: MenuStyle(
    backgroundColor: WidgetStateProperty.all(colors.card),
    shape: WidgetStateProperty.all(AppRadius.r16Shape),
    surfaceTintColor: WidgetStateProperty.all(colors.divider),
  ),
);
