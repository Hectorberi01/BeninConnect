import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:flutter/material.dart';

enum ToastKind { info, success, error }

/// Message bref en bas de l'écran ; reste visible même si la page change.
abstract final class AppToast {
  /// Branché sur MaterialApp.scaffoldMessengerKey.
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static void show(String message, {ToastKind kind = ToastKind.info}) {
    final messenger = messengerKey.currentState;
    final context = messengerKey.currentContext;
    if (messenger == null || context == null) return;
    final colors = context.colors;
    final background = switch (kind) {
      ToastKind.info => colors.toast,
      ToastKind.success => colors.success,
      ToastKind.error => colors.error,
    };
    final foreground = kind == ToastKind.info ? colors.onToast : Colors.white;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          // Au-dessus de la barre d'onglets flottante.
          margin: const EdgeInsets.fromLTRB(16, 0, 16, LayoutMetrics.tabBarHeight + 28),
          backgroundColor: background,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Text(message, style: AppTextStyles.body.copyWith(color: foreground)),
        ),
      );
  }

  /// Fonction pas encore portée depuis l'application Expo.
  static void comingSoon() => show('Bientôt disponible dans la version Flutter.');
}
