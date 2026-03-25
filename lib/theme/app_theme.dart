import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFEAEFF2),
    cardColor: const Color(0xFFF8FAFB),
    primaryColor: const Color(0xFF1F8A70),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F8A70),
      brightness: Brightness.light,
      surface: const Color(0xFFF8FAFB),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFEAEFF2),
      elevation: 0,
      foregroundColor: Color(0xFF102A43),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF102A43),
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Color(0xFF5C6B73),
      ),
    ),
    dividerColor: Color(0xFFD8E0E5),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF000000),
    cardColor: const Color(0xFF121212),
    primaryColor: const Color(0xFF1F8A70),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F8A70),
      brightness: Brightness.dark,
      surface: const Color(0xFF121212),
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
    dividerColor: Color(0xFF222222),
  );
}