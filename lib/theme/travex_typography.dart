import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:travex/theme/travex_colors.dart';

/// Police unique Travex — Sora (géométrique, premium, lisible).
class TravexTypography {
  TravexTypography._();

  static String get fontFamily => GoogleFonts.sora().fontFamily!;

  static TextStyle style({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.sora(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? TravexColors.textMain,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
    );
  }

  static TextTheme textTheme([TextTheme? base, Color? color, Color? muted]) {
    final ink = color ?? TravexColors.textMain;
    final soft = muted ?? TravexColors.textMuted;
    final seed = GoogleFonts.soraTextTheme(base);
    return seed.copyWith(
      displayLarge: seed.displayLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.4,
        color: ink,
      ),
      displayMedium: seed.displayMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        color: ink,
      ),
      displaySmall: seed.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        color: ink,
      ),
      headlineLarge: seed.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        color: ink,
      ),
      headlineMedium: seed.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: ink,
      ),
      headlineSmall: seed.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: ink,
      ),
      titleLarge: seed.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      titleMedium: seed.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      titleSmall: seed.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyLarge: seed.bodyLarge?.copyWith(
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: ink,
      ),
      bodyMedium: seed.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        height: 1.45,
        color: soft,
      ),
      bodySmall: seed.bodySmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: soft,
      ),
      labelLarge: seed.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: ink,
      ),
      labelMedium: seed.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      labelSmall: seed.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: soft,
      ),
    );
  }
}
