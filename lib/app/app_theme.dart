import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF101411);
  static const surface = Color(0xFF1A201C);
  static const navigation = Color(0xFF171C18);
  static const border = Color(0xFF292F2A);
  static const accent = Color(0xFFB8E08C);
  static const onAccent = Color(0xFF17210E);
  static const illustration = Color(0xFFDDE8D4);
  static const plant = Color(0xFF607D4D);
}

abstract final class AppTheme {
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.surface,
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
    ),
    fontFamily: 'Raleway',
  );
}
