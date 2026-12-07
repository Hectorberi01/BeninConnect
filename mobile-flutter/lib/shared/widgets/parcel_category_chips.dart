import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/presentation/mappers/parcel_icons.dart';
import 'package:beninconnect/shared/widgets/toggle_chip.dart';
import 'package:flutter/material.dart';

/// Types de colis à cocher (allowed : types proposés).
class ParcelCategoryChips extends StatelessWidget {
  const ParcelCategoryChips({
    super.key,
    required this.selected,
    required this.onChanged,
    this.allowed = ParcelCategory.values,
  });

  final List<ParcelCategory> selected;
  final ValueChanged<List<ParcelCategory>> onChanged;
  final List<ParcelCategory> allowed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in allowed)
          ToggleChip(
            label: category.label,
            icon: ParcelIcons.of(category),
            selected: selected.contains(category),
            onTap: () => onChanged(
              selected.contains(category)
                  ? [for (final c in selected) if (c != category) c]
                  : [...selected, category],
            ),
          ),
      ],
    );
  }
}
