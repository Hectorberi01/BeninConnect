import 'package:beninconnect/features/search/domain/rules/search_rules.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/toggle_chip.dart';
import 'package:flutter/material.dart';

/// Invite à taper 2 caractères, avec des suggestions.
class SearchSuggestions extends StatelessWidget {
  const SearchSuggestions({super.key, required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MutedText('Tapez au moins 2 caractères. Suggestions :'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in SearchRules.suggestions)
                ToggleChip(label: s, icon: Icons.search, selected: false, onTap: () => onSelected(s)),
            ],
          ),
        ],
      ),
    );
  }
}
