import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/profile/domain/entities/profile_rules.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_edit/widgets/interest_chip.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Choix des centres d'intérêt (6 au plus).
class InterestsPicker extends StatelessWidget {
  const InterestsPicker({super.key, required this.selected, required this.onToggle, this.error});

  final List<String> selected;
  final ValueChanged<String> onToggle;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Centres d'intérêt (${selected.length}/${ProfileRules.maxInterests})",
          style: AppTextStyles.label.copyWith(color: colors.text),
        ),
        const SizedBox(height: 4),
        if (error case final error?)
          Text(error, style: AppTextStyles.caption.copyWith(color: colors.error))
        else
          const MutedText("Choisissez jusqu'à ${ProfileRules.maxInterests} thèmes."),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final interest in ProfileRules.interests)
              InterestChip(
                label: interest,
                selected: selected.contains(interest),
                onTap: () => onToggle(interest),
              ),
          ],
        ),
      ],
    );
  }
}
