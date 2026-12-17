import 'package:flutter/material.dart';
import 'package:travex/widgets/app/app_toast.dart';

enum AppSnackType { info, success, error, warning }

class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context, {
    required String message,
    AppSnackType type = AppSnackType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    AppToast.show(
      context,
      message: message,
      kind: switch (type) {
        AppSnackType.success => AppToastKind.success,
        AppSnackType.error => AppToastKind.error,
        AppSnackType.warning => AppToastKind.warning,
        AppSnackType.info => AppToastKind.info,
      },
    );
  }
}
