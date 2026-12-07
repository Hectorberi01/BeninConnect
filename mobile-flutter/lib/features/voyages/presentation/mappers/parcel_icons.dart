import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:flutter/material.dart';

/// Icône de chaque type de colis.
abstract final class ParcelIcons {
  static IconData of(ParcelCategory category) => switch (category) {
        ParcelCategory.documents => Icons.description_outlined,
        ParcelCategory.clothes => Icons.checkroom_outlined,
        ParcelCategory.dryFood => Icons.rice_bowl_outlined,
        ParcelCategory.electronics => Icons.smartphone_outlined,
        ParcelCategory.cosmetics => Icons.spa_outlined,
        ParcelCategory.other => Icons.inventory_2_outlined,
      };
}
