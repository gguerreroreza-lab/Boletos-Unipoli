import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF1B3F8B);
  static const Color dark = Color(0xFF14264F);
  static const Color accent = Color(0xFFF5B301);
  static const Color topBackground = Color(0xFFF4F8FC);
  static const Color bottomBackground = Color(0xFFEDEEF2);
  static const Color fieldBorder = Color(0xFFD3D6DD);
  static const Color textGrey = Color(0xFF5F6368);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primary),
        primaryColor: primary,
        scaffoldBackgroundColor: bottomBackground,
      );
}
