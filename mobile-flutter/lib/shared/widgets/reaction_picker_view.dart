import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Rangée d'emojis proposés ; la réaction actuelle est mise en évidence.
class ReactionPickerView extends StatelessWidget {
  const ReactionPickerView({super.key, required this.current, required this.onPicked});

  final String? current;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final emoji in Reactions.available)
                  Semantics(
                    button: true,
                    selected: emoji == current,
                    label: 'Réagir $emoji',
                    child: GestureDetector(
                      onTap: () => onPicked(emoji),
                      child: Container(
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: emoji == current ? colors.primaryLight : Colors.transparent,
                        ),
                        child: Text(emoji, style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                  ),
              ],
            ),
            if (current != null) ...[
              const SizedBox(height: 8),
              const MutedText('Touchez votre réaction pour la retirer'),
            ],
          ],
        ),
      ),
    );
  }
}
