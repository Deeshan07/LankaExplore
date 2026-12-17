
import 'package:flutter/material.dart';

class AppTheme {
  static const Color forestGreen = Color(0xFF174B35);
  static const Color cream = Color(0xFFF6F1E7);
  static const Color gold = Color(0xFFD6AD55);
  static const Color darkText = Color(0xFF26342D);
  static const Color white = Color(0xFFFFFFFF);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(
      seedColor: forestGreen,
      primary: forestGreen,
      secondary: gold,
      surface: white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: forestGreen,
      foregroundColor: white,
      centerTitle: false,
    ),
  );
}
