import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';
import 'package:travex/utils/travex_page_route.dart';

ThemeData buildTravexTheme({bool dark = false}) {
  final ui = dark ? TravexScheme.dark : TravexScheme.light;
  final textTheme = TravexTypography.textTheme(null, ui.text, ui.muted);

  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    fontFamily: TravexTypography.fontFamily,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    colorScheme: ColorScheme.fromSeed(
      seedColor: TravexColors.primary,
      primary: TravexColors.primary,
      secondary: TravexColors.primaryLight,
      error: TravexColors.error,
      surface: ui.card,
      brightness: dark ? Brightness.dark : Brightness.light,
    ),
    scaffoldBackgroundColor: ui.canvas,
    splashFactory: NoSplash.splashFactory,
    splashColor: Colors.transparent,
    highlightColor: const Color(0x121E1B4B),
    hoverColor: Colors.transparent,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: ui.canvas,
      foregroundColor: ui.text,
      systemOverlayStyle:
          dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      titleTextStyle: TravexTypography.style(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TravexColors.primaryDark,
        foregroundColor: TravexColors.white,
        disabledBackgroundColor: const Color(0xFFE7E9EE),
        disabledForegroundColor: TravexColors.textMuted,
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: TravexTypography.style(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: TravexColors.white,
        ),
      ).copyWith(
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return Colors.white.withValues(alpha: 0.14);
          }
          return null;
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TravexColors.textMain,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: TravexColors.border, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: TravexTypography.style(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: TravexColors.primary,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: TravexTypography.style(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: TravexColors.primary,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      minVerticalPadding: 10,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      iconColor: TravexColors.primaryDark,
      titleTextStyle: TravexTypography.style(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      subtitleTextStyle: TravexTypography.style(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: TravexColors.textMuted,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: TravexColors.surface,
      selectedColor: TravexColors.primaryDark,
      disabledColor: TravexColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      labelStyle: TravexTypography.style(
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      secondaryLabelStyle: TravexTypography.style(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: TravexColors.white,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      showCheckmark: false,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: ui.card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: TravexTypography.style(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: ui.text,
      ),
      contentTextStyle: TravexTypography.style(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: ui.muted,
        height: 1.4,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: ui.card,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: TravexColors.border,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? ui.card : TravexColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      hintStyle: TravexTypography.style(
        color: TravexColors.textMuted,
        fontWeight: FontWeight.w500,
      ),
      labelStyle: TravexTypography.style(
        color: TravexColors.textMuted,
        fontWeight: FontWeight.w600,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: TravexColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: TravexColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: TravexColors.error, width: 1.6),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return TravexColors.primary;
        return TravexColors.surface;
      }),
      side: const BorderSide(color: TravexColors.border, width: 1.4),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return TravexColors.primary;
        return TravexColors.textMuted;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return TravexColors.white;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return TravexColors.primary;
        return TravexColors.border;
      }),
    ),
    dividerTheme: const DividerThemeData(
      color: TravexColors.border,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: TravexColors.primaryDark,
      contentTextStyle: TravexTypography.style(
        color: TravexColors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: TravexPageTransitionsBuilder(),
        TargetPlatform.iOS: TravexPageTransitionsBuilder(),
        TargetPlatform.macOS: TravexPageTransitionsBuilder(),
        TargetPlatform.windows: TravexPageTransitionsBuilder(),
        TargetPlatform.linux: TravexPageTransitionsBuilder(),
      },
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: TravexColors.primaryDark,
        borderRadius: BorderRadius.circular(10),
      ),
      textStyle: TravexTypography.style(
        color: TravexColors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
