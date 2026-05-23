import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF1890FF);
  static const Color danger = Color(0xFFFF4D4F);
  static const Color success = Color(0xFF52C41A);
  static const Color bg = Color(0xFFF0F2F5);

  static ThemeData get light => ThemeData(
        colorSchemeSeed: primary,
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
}
