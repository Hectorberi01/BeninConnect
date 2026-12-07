import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/communities/presentation/pages/community_detail/logic/community_tab.dart';
import 'package:flutter/material.dart';

/// Sélecteur Publications / Membres / Événements.
class CommunityTabBar extends StatelessWidget {
  const CommunityTabBar({
    super.key,
    required this.selected,
    required this.memberCount,
    required this.onSelected,
  });

  final CommunityTab selected;
  final int memberCount;
  final ValueChanged<CommunityTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labels = {
      CommunityTab.posts: 'Publications',
      CommunityTab.members: 'Membres ($memberCount)',
      CommunityTab.events: 'Événements',
    };
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.glass,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Row(
        children: [
          for (final entry in labels.entries)
            Expanded(
              child: Semantics(
                selected: entry.key == selected,
                button: true,
                child: GestureDetector(
                  onTap: () => onSelected(entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: entry.key == selected ? colors.surface : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: entry.key == selected ? AppShadows.depth(colors) : null,
                    ),
                    child: Text(
                      entry.value,
                      style: AppTextStyles.label.copyWith(
                        color: entry.key == selected ? colors.primary : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
