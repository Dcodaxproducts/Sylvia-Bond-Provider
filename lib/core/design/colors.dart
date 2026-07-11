import 'package:sylvia_bond_provider/imports.dart';

const AppColors lightColors = AppColors(
  background: Color(0xFFFFFFFF),
  card: Color(0xFFFFFFFF),
  shadow: Color(0xFFE8E8E8),
  divider: Color(0xFFE5E5E5),
  disabled: Color(0xFFA0A0A0),
  // hint: Color(0xFFBBBBBB),
  hint: Color(0xFFA5A5A5),
  text: Color(0xFF222222),
  icon: Color(0xFF222222),
  inversePrimary: Color(0xFF16A34A),
  primaryContainer: Color(0xFFEFEDFF),
);

const AppColors darkColors = AppColors(
  background: Color(0xFF1E1E1E),
  card: Color(0xFF2A2A2A),
  shadow: Color(0xFF3A3A3A),
  divider: Color(0xFFE5E5E5),
  disabled: Color(0xFFB0B0B0),
  hint: Color(0xFFA5A5A5),
  text: Colors.white,
  icon: Color(0xFF909090),
  inversePrimary: Color(0xFF16A34A),
  primaryContainer: Color(0xFF575757),
);

/// Model-based color palette for the app.
///
/// Usage:
///   - Brand colors (shared): `AppColors.primary`, `AppColors.secondary` (const-safe)
///   - Theme colors: `lightColors.background`, `darkColors.card`, etc.
class AppColors {
  final Color background;
  final Color card;
  final Color shadow;
  final Color divider;
  final Color disabled;
  final Color hint;
  final Color text;
  final Color icon;
  final Color inversePrimary;
  final Color primaryContainer;

  const AppColors({
    required this.background,
    required this.card,
    required this.shadow,
    required this.divider,
    required this.disabled,
    required this.hint,
    required this.text,
    required this.icon,
    required this.inversePrimary,
    required this.primaryContainer,
  });

  // ─── Brand colors (shared across themes, const-safe) ───────
  static const Color primary = Color(0xFF8429A5);
  static const Color secondary = Color(0xFF222222);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color neutral = Color(0xFF6B7280);
  static const Color transparent = Colors.transparent;
  // static const Color primaryContainer = Color(0xFFEFEDFF);
  // static const LinearGradient primaryGradient = LinearGradient(
  //   colors: [secondary, primary],
  //   stops: [0.2, 1.0],
  //   begin: Alignment.bottomLeft,
  //   end: Alignment.topRight,
  // );

  static const List<BoxShadow> primaryShadow = [
    BoxShadow(color: Color(0x385B5B5B), blurRadius: 49), // 0x38 = 22% alpha
  ];

  static List<BoxShadow> secondryShadow = [
    BoxShadow(
      color: const Color(0xFFD3D1D8).withValues(alpha: 0.25),
      blurRadius: 30.sp,
      offset: Offset(0, 10.sp),
    ),
  ];
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, Color(0xFFA437B5), Color(0xFFE745C4)],
    stops: [0.0, 0.5, 1.0],
  );
  static const LinearGradient secondryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF6B3FA0), Color(0xFF5A4CBD)],
  );
}
