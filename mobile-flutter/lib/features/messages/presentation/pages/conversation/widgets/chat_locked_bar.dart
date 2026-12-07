import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Discussion bloquée : plus de nouveaux messages.
class ChatLockedBar extends StatelessWidget {
  const ChatLockedBar({super.key, required this.otherName, required this.blockedByMe, required this.onUnblock});

  final String otherName;
  final bool blockedByMe;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.paddingOf(context).bottom + 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.person_off_outlined, color: colors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: MutedText(
              blockedByMe
                  ? 'Vous avez bloqué $otherName. Débloquez ce membre pour lui écrire.'
                  : 'Vous ne pouvez plus répondre à cette discussion.',
            ),
          ),
          if (blockedByMe)
            TextButton(
              onPressed: onUnblock,
              child: Text('Débloquer', style: AppTextStyles.label.copyWith(color: colors.primary)),
            ),
        ],
      ),
    );
  }
}
