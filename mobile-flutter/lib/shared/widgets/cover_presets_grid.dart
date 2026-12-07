import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Couvertures proposées ; la sélection est encadrée.
class CoverPresetsGrid extends StatelessWidget {
  const CoverPresetsGrid({super.key, required this.paths, required this.selected, required this.onSelected});

  final List<String> paths;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 10, bottom: 6),
          child: MutedText('Ou choisissez une image proposée :'),
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 16 / 10,
          children: [
            for (final path in paths)
              Semantics(
                button: true,
                selected: path == selected,
                label: 'Couverture proposée',
                child: GestureDetector(
                  onTap: () => onSelected(path),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: path == selected ? colors.primary : Colors.transparent, width: 3),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: AppImage(path: path),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
