import 'package:material_ui/material_ui.dart';

abstract final class CharivaTheme {
  static const Color saffron = Color(0xFFE88A1A);
  static const Color maroon = Color(0xFF7A1F2B);
  static const Color gold = Color(0xFFD4A017);
  static const Color cream = Color(0xFFFFF8EF);
  static const Color pastelPeach = Color(0xFFFBE7D3);
  static const Color pastelRose = Color(0xFFF8EDEA);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: saffron,
      brightness: brightness,
      primary: isLight ? maroon : const Color(0xFFF2C57C),
      onPrimary: isLight ? Colors.white : const Color(0xFF3A1A00),
      secondary: isLight ? saffron : const Color(0xFFFFCC80),
      tertiary: isLight ? const Color(0xFF8B5E1A) : const Color(0xFFE7C98A),
      surface: isLight ? cream : const Color(0xFF1A1411),
      onSurface: isLight ? const Color(0xFF2D1A12) : const Color(0xFFF6EEE6),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: isLight ? const Color(0xFFFFFCF7) : const Color(0xFF2A211B),
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shadowColor: maroon.withValues(alpha: 0.12),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: gold.withValues(alpha: isLight ? 0.28 : 0.18)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isLight ? const Color(0xFFFFF1DF) : const Color(0xFF241B16),
        indicatorColor: saffron.withValues(alpha: 0.28),
        elevation: 3,
        shadowColor: maroon.withValues(alpha: 0.15),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w600, color: scheme.onSurface),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        side: BorderSide.none,
        backgroundColor: isLight ? pastelPeach : const Color(0xFF3A2C22),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: maroon,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      dividerTheme: DividerThemeData(color: gold.withValues(alpha: 0.2)),
    );
  }
}
