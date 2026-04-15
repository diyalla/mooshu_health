import 'package:flutter/material.dart';

class AppTheme {
  // ── Light theme ────────────────────────────────────────────────────────────
  // Scaffold is a medium-contrast blue-grey so white cards pop against it.
  // Text uses deep navy/slate instead of pure black for a softer but readable look.
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFD2DCE6), // blue-grey — clearly darker than cards
    cardColor: const Color(0xFFF2F6FA),               // off-white cards that contrast the background
    primaryColor: const Color(0xFF1F8A70),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F8A70),
      brightness: Brightness.light,
      surface: const Color(0xFFF2F6FA),
      background: const Color(0xFFD2DCE6),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFD2DCE6),
      elevation: 0,
      foregroundColor: Color(0xFF0E2A40),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0E2A40), // deep navy — readable on any light surface
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Color(0xFF3D5166), // mid-blue-grey — softer than pure black
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFFF2F6FA),
    ),
    dividerColor: const Color(0xFFB8C8D8),
  );

  // ── Dark theme — unchanged ─────────────────────────────────────────────────
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF000000),
    cardColor: const Color(0xFF121212),
    primaryColor: const Color(0xFF1F8A70),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F8A70),
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF000000),
      elevation: 0,
      foregroundColor: Colors.white,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Color(0xFFB8B8B8),
      ),
    ),
    dividerColor: const Color(0xFF222222),
  );
}
