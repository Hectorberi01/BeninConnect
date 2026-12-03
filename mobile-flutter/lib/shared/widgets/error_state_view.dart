import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/circle_icon.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Erreur de chargement avec bouton « Réessayer ».
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleIcon(icon: Icons.wifi_off, color: colors.error, background: colors.errorLight, size: 64),
          const SizedBox(height: 16),
          Text('Oups, un problème', style: AppTextStyles.h3.copyWith(color: colors.text)),
          const SizedBox(height: 6),
          MutedText(message, textAlign: TextAlign.center),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            AppButton(label: 'Réessayer', icon: Icons.refresh, onPressed: onRetry),
          ],
        ],
      ),
    );
  }
}
