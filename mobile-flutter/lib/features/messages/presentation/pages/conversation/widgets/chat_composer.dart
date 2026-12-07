import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/messages/domain/rules/message_rules.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/composer_round_button.dart';
import 'package:flutter/material.dart';

/// Saisie : trombone, texte, puis envoyer (ou micro quand le champ est vide).
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isEditing,
    required this.busy,
    required this.onAttach,
    required this.onSend,
    required this.onRecord,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isEditing;

  /// Envoi en cours (texte ou fichier).
  final bool busy;
  final VoidCallback onAttach;
  final VoidCallback onSend;
  final VoidCallback onRecord;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final hasText = value.text.trim().isNotEmpty;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isEditing)
              IconButton(
                tooltip: 'Joindre une photo ou un document',
                icon: Icon(Icons.attach_file, color: colors.textSecondary),
                onPressed: busy ? null : onAttach,
              ),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                minLines: 1,
                maxLines: 5,
                maxLength: MessageRules.maxLength,
                textCapitalization: TextCapitalization.sentences,
                style: AppTextStyles.body.copyWith(color: colors.text),
                decoration: InputDecoration(
                  hintText: 'Votre message…',
                  counterText: '',
                  filled: true,
                  fillColor: colors.surfaceVariant,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(21), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (hasText || isEditing)
              ComposerRoundButton(
                icon: isEditing ? Icons.check : Icons.send,
                tooltip: isEditing ? 'Enregistrer la modification' : 'Envoyer',
                color: hasText ? colors.primary : colors.border,
                onPressed: busy ? null : onSend,
              )
            else
              ComposerRoundButton(
                icon: Icons.mic,
                tooltip: 'Enregistrer un message vocal',
                color: colors.primary,
                onPressed: busy ? null : onRecord,
              ),
          ],
        );
      },
    );
  }
}
