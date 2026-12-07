import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/shared/models/select_option.dart';

/// Options du choix de catégorie : parents puis sous-catégories en retrait.
abstract final class CategoryOptions {
  static List<SelectOption<String?>> of(List<ServiceCategory> tree) => [
        const SelectOption(value: null, label: 'Toutes les catégories'),
        for (final parent in tree) ...[
          SelectOption(value: parent.id, label: parent.name),
          for (final child in parent.children) SelectOption(value: child.id, label: '   ${child.name}'),
        ],
      ];
}
