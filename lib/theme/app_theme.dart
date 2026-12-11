import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const bg = Color(0xFF0A0C0B);
  static const surface = Color(0xFF111413);
  static const border = Color(0xFF222826);
  static const lime = Color(0xFFC8FF2E);
  static const onLime = Color(0xFF0A0C0B);
  static const textPrimary = Color(0xFFF4F6F2);
  static const textMuted = Color(0xFF8A918D);
  static const error = Color(0xFFFF6B5E);
}

class AppTheme {
  static TextStyle display(double size, {Color color = AppColors.textPrimary}) =>
      GoogleFonts.barlowCondensed(
        fontSize: size,
        fontWeight: FontWeight.w700,
        height: 1.0,
        color: color,
      );

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.manropeTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      textTheme: textTheme,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.lime,
        onPrimary: AppColors.onLime,
        surface: AppColors.surface,
        error: AppColors.error,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        prefixIconColor: AppColors.textMuted,
        suffixIconColor: AppColors.textMuted,
        errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.lime, 1.5),
        errorBorder: border(AppColors.error),
        focusedErrorBorder: border(AppColors.error, 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.onLime,
          disabledBackgroundColor: AppColors.lime.withValues(alpha: 0.7),
          disabledForegroundColor: AppColors.onLime,
          minimumSize: const Size.fromHeight(56),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle:
          GoogleFonts.manrope(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size.fromHeight(56),
          side: const BorderSide(color: AppColors.border),
          backgroundColor: AppColors.surface,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle:
          GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lime,
          textStyle:
          GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}