// Keep the standard Flutter import for compatibility with existing college projects.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class LoopColors {
  static const green = Color(0xFF0A5C37);
  static const dark = Color(0xFF173D2C);
  static const lime = Color(0xFFE8F5C7);
  static const background = Color(0xFFFCFBF8);
  static const muted = Color(0xFF737A73);
  static const border = Color(0xFFE4E8DF);
}

ThemeData loopTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: LoopColors.green,
    primary: LoopColors.green,
    surface: LoopColors.background,
    secondary: LoopColors.lime,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: scheme,
    scaffoldBackgroundColor: LoopColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: LoopColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 30,
        height: 1.15,
        fontWeight: FontWeight.w800,
        letterSpacing: -1,
        color: LoopColors.dark,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 25,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -.5,
        color: LoopColors.dark,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: LoopColors.dark,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: LoopColors.dark,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 15,
        height: 1.5,
        color: LoopColors.dark,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        height: 1.45,
        color: LoopColors.dark,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontSize: 11,
        height: 1.4,
        color: LoopColors.muted,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: LoopColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: LoopColors.border),
      ),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 13,
        color: LoopColors.muted,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 46),
        side: const BorderSide(color: LoopColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      side: BorderSide.none,
      selectedColor: LoopColors.lime,
      backgroundColor: Colors.white,
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        color: LoopColors.dark,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: LoopColors.border,
      thickness: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
