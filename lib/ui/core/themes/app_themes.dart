import 'package:flutter/material.dart';

abstract class AppTheme {
  static ThemeData get main {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF0B5CAD),
      scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }
}
