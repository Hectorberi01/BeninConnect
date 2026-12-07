import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/widgets/quick_emoji_bar.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Saisie d'un commentaire : emojis rapides, réponse en cours, champ et « Publier ».
class CommentComposer extends StatelessWidget {
  const CommentComposer({
    super.key,
    required this.me,
    required this.controller,
    required this.focusNode,
    required this.isSending,
    required this.onSend,
    required this.onEmoji,
    required this.onCancelReply,
    this.replyingTo,
    this.error,
  });

  final User me;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isSending;
  final VoidCallback onSend;
  final ValueChanged<String> onEmoji;
  final VoidCallback onCancelReply;

  /// Nom de l'auteur du commentaire auquel on répond.
  final String? replyingTo;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 0, 12, keyboardOpen ? 8 : MediaQuery.paddingOf(context).bottom + 8),
      decoration: BoxDecoration(color: colors.surface, border: Border(top: BorderSide(color: colors.border))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuickEmojiBar(onPicked: onEmoji),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(error!, style: AppTextStyles.caption.copyWith(color: colors.error)),
            ),
          if (replyingTo != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
              child: Row(
                children: [
                  Expanded(child: MutedText('Réponse à $replyingTo', maxLines: 1)),
                  Semantics(
                    button: true,
                    label: 'Annuler la réponse',
                    child: GestureDetector(
                      onTap: onCancelReply,
                      child: Icon(Icons.close, size: 18, color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppAvatar(
                initials: me.initials,
                color: ColorParser.fromHex(me.avatarColor),
                imagePath: me.avatarImage,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(left: 14, right: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          focusNode: focusNode,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: 1000,
                          textCapitalization: TextCapitalization.sentences,
                          style: AppTextStyles.body.copyWith(color: colors.text),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            counterText: '',
                            isCollapsed: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 11),
                            hintText: replyingTo != null ? 'Écrire une réponse…' : 'Ajouter un commentaire…',
                            hintStyle: AppTextStyles.body.copyWith(color: colors.textSecondary),
                          ),
                        ),
                      ),
                      if (controller.text.trim().isNotEmpty)
                        TextButton(
                          onPressed: isSending ? null : onSend,
                          child: Text(
                            'Publier',
                            style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.primary),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
