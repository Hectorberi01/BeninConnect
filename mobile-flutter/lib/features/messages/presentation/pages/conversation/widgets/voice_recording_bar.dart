import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/composer_round_button.dart';
import 'package:flutter/material.dart';

/// Enregistrement en cours : annuler, durée, envoyer.
class VoiceRecordingBar extends StatelessWidget {
  const VoiceRecordingBar({super.key, required this.elapsed, required this.onCancel, required this.onSend});

  final Duration elapsed;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        ComposerRoundButton(
          icon: Icons.delete_outline,
          tooltip: "Annuler l'enregistrement",
          color: colors.surfaceVariant,
          iconColor: colors.error,
          onPressed: onCancel,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(color: colors.surfaceVariant, borderRadius: BorderRadius.circular(21)),
            child: Row(
              children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: colors.error, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Text(
                  'Enregistrement… ${DateFormatter.duration(elapsed.inMilliseconds)}',
                  style: AppTextStyles.body.copyWith(color: colors.text),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        ComposerRoundButton(
          icon: Icons.send,
          tooltip: 'Envoyer le message vocal',
          color: colors.primary,
          onPressed: onSend,
        ),
      ],
    );
  }
}
