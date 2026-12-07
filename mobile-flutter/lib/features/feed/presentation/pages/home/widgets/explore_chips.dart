import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/logic/explore_shortcut.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Raccourcis colorés sous la bannière : Services, Voyages (si ouverts), Emplois, Événements.
class ExploreChips extends StatelessWidget {
  const ExploreChips({super.key, required this.voyagesEnabled});

  final bool voyagesEnabled;

  @override
  Widget build(BuildContext context) {
    final items = ExploreShortcut.all(voyagesEnabled: voyagesEnabled);
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final item = items[i];
          return Semantics(
            button: true,
            label: 'Voir les ${item.label.toLowerCase()} disponibles',
            child: Material(
              color: item.color,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => context.push(item.route),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Icon(item.icon, size: 18, color: Colors.white),
                      const SizedBox(width: 7),
                      ExcludeSemantics(
                        child: Text(
                          item.label,
                          style: AppTextStyles.label.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
