import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Palette {
  Palette._();

  static const background = Color(0xFF080A09);
  static const surface = Color(0xFF111412);
  static const surfaceHigh = Color(0xFF1A1D1B);
  static const border = Color(0x14FFFFFF);

  static const lime = Color(0xFFC6F432);
  static const limeTint = Color(0xFF1C2309);
  static const purple = Color(0xFFA78BFA);
  static const purpleTint = Color(0xFF1B1730);
  static const coral = Color(0xFFFF7A59);
  static const coralTint = Color(0xFF2A1712);

  static const muted = Color(0xFF9AA09A);
  static const dim = Color(0xFF666C66);
}

class Fonts {
  Fonts._();

  /// Big condensed headings
  static TextStyle display(double size, {Color color = Colors.white}) {
    return GoogleFonts.barlowCondensed(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.05,
      color: color,
    );
  }

  /// Body and labels
  static TextStyle body(
      double size, {
        Color color = Colors.white,
        FontWeight weight = FontWeight.w600,
        double? letterSpacing,
      }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }
}