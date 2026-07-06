import 'package:sylvia_bond_provider/imports.dart';

/// Global switch theme matching the CustomSwitch/Figma design.
SwitchThemeData switchTheme(AppColors colors) {
  return SwitchThemeData(
    thumbColor: WidgetStateProperty.all(Colors.white),
    trackColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return AppColors.primary;
      return const Color(0xFFE2E4E9); // _trackColorOff from CustomSwitch
    }),
    trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    trackOutlineWidth: WidgetStateProperty.all(0),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}
