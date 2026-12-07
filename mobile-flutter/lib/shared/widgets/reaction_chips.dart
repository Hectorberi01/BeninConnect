import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:flutter/material.dart';

/// Résumé des réactions ; un appui bascule l'emoji.
class ReactionChips extends StatelessWidget {
  const ReactionChips({
    super.key,
    required this.reactions,
    required this.currentUserId,
    required this.onToggle,
  });

  final List<Reaction> reactions;
  final String currentUserId;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final groups = Reactions.group(reactions, currentUserId);
    if (groups.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final g in groups)
          Semantics(
            button: true,
            selected: g.mine,
            label: '${g.emoji} ${g.count} réaction${g.count > 1 ? 's' : ''}',
            child: GestureDetector(
              onTap: () => onToggle(g.emoji),
              child: Container(
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: g.mine ? colors.primaryLight : colors.glassStrong,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: g.mine ? colors.primary : colors.glassBorder),
                  boxShadow: AppShadows.depth(colors),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(g.emoji, style: const TextStyle(fontSize: 14)),
                    if (g.count > 1) ...[
                      const SizedBox(width: 3),
                      Text(
                        '${g.count}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: g.mine ? colors.primaryDark : colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
