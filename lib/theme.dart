import 'package:flutter/material.dart';

const kBrand = Color(0xFF0F6E56);

/// Accent color per level (A1 green, A2 teal, B1 blue, B2 violet).
const levelColors = <String, Color>{
  'A1': Color(0xFF0F6E56),
  'A2': Color(0xFF1D7A8C),
  'B1': Color(0xFF3B5BA9),
  'B2': Color(0xFF7A4BA8),
};

/// Icon per level.
const levelIcons = <String, IconData>{
  'A1': Icons.looks_one_rounded,
  'A2': Icons.looks_two_rounded,
  'B1': Icons.looks_3_rounded,
  'B2': Icons.looks_4_rounded,
};

ThemeData buildAppTheme({Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  final bg = dark ? const Color(0xFF161615) : const Color(0xFFF7F7F5);
  final cardColor = dark ? const Color(0xFF1F1F1D) : Colors.white;
  final borderColor = dark ? const Color(0x1FFFFFFF) : const Color(0x14000000);
  final scheme = ColorScheme.fromSeed(
    seedColor: kBrand,
    brightness: brightness,
    surface: cardColor,
  );
  final radius = BorderRadius.circular(14);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: cardColor,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        side: BorderSide(color: scheme.outlineVariant),
        foregroundColor: scheme.onSurface,
      ),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: kBrand.withValues(alpha: 0.12),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
