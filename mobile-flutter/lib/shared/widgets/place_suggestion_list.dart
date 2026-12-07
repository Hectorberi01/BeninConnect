import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Suggestion de lieu sous un champ.
typedef PlaceSuggestion = ({String label, VoidCallback onTap});

/// Liste des suggestions de ville ou de pays.
class PlaceSuggestionList extends StatelessWidget {
  const PlaceSuggestionList({super.key, required this.items});

  final List<PlaceSuggestion> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final item in items)
            InkWell(
              onTap: item.onTap,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(color: colors.text),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
