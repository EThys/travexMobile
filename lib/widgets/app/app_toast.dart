import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:toastification/toastification.dart';
import 'package:travex/theme/travex_colors.dart';
import 'package:travex/theme/travex_typography.dart';

enum AppToastKind { info, success, warning, error }

/// Carte courte en haut de l’écran : fond blanc, icône colorée, texte sombre.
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
    if (kind == AppToastKind.error) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    toastification.dismissAll();
    toastification.show(
      context: context,
      type: tone.type,
      style: ToastificationStyle.flatColored,
      alignment: Alignment.topCenter,
      autoCloseDuration: Duration(
        milliseconds: kind == AppToastKind.error || kind == AppToastKind.warning
            ? 4200
            : 2800,
      ),
      showProgressBar: false,
      closeOnClick: true,
      pauseOnHover: false,
      dragToClose: true,
      applyBlurEffect: false,
      borderRadius: BorderRadius.circular(14),
      backgroundColor: TravexColors.white,
      foregroundColor: TravexColors.textMain,
      primaryColor: tone.color,
      closeButton: const ToastCloseButton(showType: CloseButtonShowType.none),
      icon: Icon(tone.icon, color: tone.color),
      title: Text(
        text,
        style: TravexTypography.style(
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
          height: 1.35,
          color: TravexColors.textMain,
        ),
      ),
    );
  }
}

class _Tone {
  final Color color;
  final IconData icon;
  final ToastificationType type;

  const _Tone({
    required this.color,
    required this.icon,
    required this.type,
  });

  static _Tone of(AppToastKind kind) {
    return switch (kind) {
      AppToastKind.success => const _Tone(
          color: TravexColors.success,
          icon: Icons.check_circle_outline_rounded,
          type: ToastificationType.success,
        ),
      AppToastKind.error => const _Tone(
          color: TravexColors.error,
          icon: Icons.error_outline_rounded,
          type: ToastificationType.error,
        ),
      AppToastKind.warning => const _Tone(
          color: TravexColors.warning,
          icon: Icons.warning_amber_rounded,
          type: ToastificationType.warning,
        ),
      AppToastKind.info => const _Tone(
          color: TravexColors.primary,
          icon: Icons.check_circle_outline_rounded,
          type: ToastificationType.success,
        ),
    };
  }
}
