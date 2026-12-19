import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF102A43);
  static const blue = Color(0xFF246BFD);
  static const teal = Color(0xFF12A594);
  static const green = Color(0xFF45B98D);
  static const background = Color(0xFFF4F7FB);
  static const border = Color(0xFFE6EDF5);
  static const text = Color(0xFF1E2A3A);
  static const muted = Color(0xFF7B8794);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: text,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleMedium: TextStyle(color: text, fontWeight: FontWeight.w700),
      bodyMedium: TextStyle(color: text),
    ),
    dividerColor: border,
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blue, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}
