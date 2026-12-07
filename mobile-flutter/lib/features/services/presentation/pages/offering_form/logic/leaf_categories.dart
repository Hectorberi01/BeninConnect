import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/shared/models/select_option.dart';

/// Sous-catégories proposées pour une offre (« Beauté · Tresses »).
abstract final class LeafCategories {
  static List<ServiceCategory> of(List<ServiceCategory> tree) => [for (final p in tree) ...p.children];

  static List<SelectOption<String?>> options(List<ServiceCategory> tree) => [
        for (final parent in tree)
          for (final child in parent.children)
            SelectOption(
              value: child.id,
              label: '${parent.name} · ${child.name}',
              description: child.requiresQualification ? 'Métier réglementé' : null,
            ),
      ];
}
