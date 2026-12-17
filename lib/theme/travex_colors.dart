import 'package:flutter/material.dart';

class TravexColors {
  TravexColors._();

  static const primaryDark = Color(0xFF1E1B4B);
  static const primary = Color(0xFF2BB5A0);
  static const primaryLight = Color(0xFF5FD08A);
  static const surface = Color(0xFFF1F3F7);
  static const textMain = Color(0xFF1F2937);
  static const textMuted = Color(0xFF6B7280);
  static const error = Color(0xFFDC2626);
  static const warning = Color(0xFFF59E0B);

  static const white = Color(0xFFFFFFFF);
  static const border = Color(0xFFE5E7EB);
  static const chipBg = Color(0xFFEEF2F6);
  static const success = Color(0xFF16A34A);

  static const gradientSplash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E1B4B),
      Color(0xFF162447),
      Color(0xFF0F766E),
    ],
  );

  static const gradientBrand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );
}

/// Couleurs d’interface qui suivent le mode clair ou sombre.
class TravexScheme {
  final Color canvas;
  final Color card;
  final Color text;
  final Color muted;
  final Color line;

  const TravexScheme({
    required this.canvas,
    required this.card,
    required this.text,
    required this.muted,
    required this.line,
  });

  static const light = TravexScheme(
    canvas: TravexColors.surface,
    card: TravexColors.white,
    text: TravexColors.textMain,
    muted: TravexColors.textMuted,
    line: TravexColors.border,
  );

  static const dark = TravexScheme(
    canvas: Color(0xFF0E1116),
    card: Color(0xFF1A1E27),
    text: Color(0xFFF4F6F8),
    muted: Color(0xFFA7AEBB),
    line: Color(0xFF2C323E),
  );

  static TravexScheme of(BuildContext context) {
    final darkMode = Theme.of(context).brightness == Brightness.dark;
    return darkMode ? dark : light;
  }
}
