import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/domain/rules/message_preview.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/voice_recording_state.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/chat_composer.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/composer_context_bar.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/voice_recording_bar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Bas de la discussion : contexte (modification, réponse, envoi) et saisie ou enregistrement.
class ChatInputArea extends StatelessWidget {
  const ChatInputArea({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.editing,
    required this.replying,
    required this.replyingTo,
    required this.uploadProgress,
    required this.isSending,
    required this.recording,
    required this.onCancelContext,
    required this.onAttach,
    required this.onSend,
    required this.onRecord,
    required this.onCancelRecording,
    required this.onSendRecording,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Message? editing;
  final Message? replying;

  /// « vous-même » ou le prénom.
  final String replyingTo;
  final double? uploadProgress;
  final bool isSending;
  final VoiceRecordingState recording;
  final VoidCallback onCancelContext;
  final VoidCallback onAttach;
  final VoidCallback onSend;
  final VoidCallback onRecord;
  final VoidCallback onCancelRecording;
  final VoidCallback onSendRecording;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final progress = uploadProgress;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 4, 12, keyboardOpen ? 8 : MediaQuery.paddingOf(context).bottom + 8),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (editing case final editing?)
            ComposerContextBar(
              icon: Icons.edit_outlined,
              title: 'Modifier le message',
              excerpt: editing.content,
              cancelLabel: 'Annuler la modification',
              onCancel: onCancelContext,
            )
          else if (replying case final replying?)
            ComposerContextBar(
              icon: Icons.reply,
              title: 'Répondre à $replyingTo',
              excerpt: MessagePreview.of(replying),
              cancelLabel: 'Annuler la réponse',
              onCancel: onCancelContext,
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Align(
                alignment: Alignment.centerRight,
                child: progress != null
                    ? Text(
                        'Envoi du fichier… ${(progress * 100).round()} %',
                        style: TextStyle(fontSize: 12, color: colors.primary),
                      )
                    : const MutedText('Appui long sur un message pour réagir'),
              ),
            ),
          if (recording.isRecording)
            VoiceRecordingBar(elapsed: recording.elapsed, onCancel: onCancelRecording, onSend: onSendRecording)
          else
            ChatComposer(
              controller: controller,
              focusNode: focusNode,
              isEditing: editing != null,
              busy: isSending || progress != null,
              onAttach: onAttach,
              onSend: onSend,
              onRecord: onRecord,
              onChanged: onChanged,
            ),
        ],
      ),
    );
  }
}
