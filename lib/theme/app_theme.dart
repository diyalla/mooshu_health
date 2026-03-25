import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF4F7FA),
    cardColor: Colors.white,
    primaryColor: const Color(0xFF1F8A70),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1F8A70),
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF4F7FA),
      elevation: 0,
      foregroundColor: Color(0xFF12364F),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Color(0xFF12364F),
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        color: Color(0xFF6B7A8C),
      ),
    ),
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