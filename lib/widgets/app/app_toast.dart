import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:toastification/toastification.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

enum AppToastKind { info, success, warning, error }

/// Bandeau court en haut de l'écran, dans tout Travex.
class AppToast {
  AppToast._();

  static void show(
    BuildContext context, {
    required String message,
    AppToastKind kind = AppToastKind.info,
  }) {
    final text = message.trim();
    if (text.isEmpty) return;
    final tone = _Tone.of(kind);
    HapticFeedback.selectionClick();
    toastification.dismissAll();
    toastification.show(
      context: context,
      type: tone.type,
      style: ToastificationStyle.flat,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(milliseconds: 2600),
      animationDuration: const Duration(milliseconds: 280),
      borderRadius: BorderRadius.circular(18),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      showProgressBar: false,
      closeOnClick: true,
      dragToClose: true,
      pauseOnHover: false,
      showIcon: true,
      applyBlurEffect: false,
      backgroundColor: tone.background,
      foregroundColor: tone.foreground,
      primaryColor: tone.background,
      borderSide: BorderSide(color: tone.background),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A0F172A),
          blurRadius: 28,
          offset: Offset(0, 10),
        ),
      ],
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.none),
      icon: Icon(tone.icon, size: 22, color: tone.foreground),
      title: Text(
        text,
        style: TravexTypography.style(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: tone.foreground,
        ),
      ),
    );
  }
}

class _Tone {
  final Color background;
  final Color foreground;
  final IconData icon;
  final ToastificationType type;

  const _Tone({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.type,
  });

  static _Tone of(AppToastKind kind) {
    return switch (kind) {
      AppToastKind.success => const _Tone(
          background: TravexColors.success,
          foreground: TravexColors.white,
          icon: Icons.check_circle_rounded,
          type: ToastificationType.success,
        ),
      AppToastKind.error => const _Tone(
          background: TravexColors.error,
          foreground: TravexColors.white,
          icon: Icons.error_rounded,
          type: ToastificationType.error,
        ),
      AppToastKind.warning => const _Tone(
          background: TravexColors.warning,
          foreground: Color(0xFF1F2937),
          icon: Icons.warning_rounded,
          type: ToastificationType.warning,
        ),
      AppToastKind.info => const _Tone(
          background: TravexColors.primary,
          foreground: TravexColors.white,
          icon: Icons.check_circle_rounded,
          type: ToastificationType.success,
        ),
    };
  }
}

