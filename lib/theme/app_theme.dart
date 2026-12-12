import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const background = Color(0xFF08090B);
  static const surface = Color(0xFF111316);
  static const surfaceHigh = Color(0xFF191C20);
  static const border = Color(0xFF23272D);

  static const lime = Color(0xFFC6F432);
  static const limeTint = Color(0xFF1C2309);
  static const purple = Color(0xFFA78BFA);
  static const coral = Color(0xFFFF7A59);

  static const textPrimary = Colors.white;
  static const textSecondary = Color(0xFF9AA0A9);
  static const hint = Color(0xFF5C626B);
  static const error = Color(0xFFFF5A5F);
  static const errorTint = Color(0xFF2A1214);
}

class AppText {
  AppText._();

  static TextStyle display(double size, {Color color = AppColors.textPrimary}) {
    return GoogleFonts.barlowCondensed(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.05,
      color: color,
    );
  }

  static TextStyle label({Color color = AppColors.textSecondary}) {
    return GoogleFonts.manrope(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
      color: color,
    );
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lime,
        onPrimary: Colors.black,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceHigh,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }
}