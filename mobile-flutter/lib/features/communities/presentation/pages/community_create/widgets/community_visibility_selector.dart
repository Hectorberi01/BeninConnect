import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/communities/domain/entities/community_visibility.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Publique / Privée, avec l'explication du choix.
class CommunityVisibilitySelector extends StatelessWidget {
  const CommunityVisibilitySelector({super.key, required this.value, required this.onChanged});

  final CommunityVisibility value;
  final ValueChanged<CommunityVisibility> onChanged;

  static const _labels = {CommunityVisibility.public: 'Publique', CommunityVisibility.private: 'Privée'};

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Confidentialité', style: AppTextStyles.label.copyWith(color: colors.text)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: colors.glass,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.glassBorder),
          ),
          child: Row(
            children: [
              for (final entry in _labels.entries)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: entry.key == value,
                    child: GestureDetector(
                      onTap: () => onChanged(entry.key),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: entry.key == value ? colors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: entry.key == value ? AppShadows.depth(colors) : null,
                        ),
                        child: Text(
                          entry.value,
                          style: AppTextStyles.label.copyWith(
                            color: entry.key == value ? colors.primary : colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 16),
          child: MutedText(
            value == CommunityVisibility.public
                ? 'Tout le monde peut voir et rejoindre la communauté.'
                : "Les membres doivent être acceptés ; le contenu n'est visible que par eux.",
          ),
        ),
      ],
    );
  }
}
