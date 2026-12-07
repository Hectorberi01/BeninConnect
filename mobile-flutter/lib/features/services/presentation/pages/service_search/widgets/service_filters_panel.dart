import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/features/services/domain/entities/service_sort.dart';
import 'package:beninconnect/features/services/domain/rules/service_filters.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/category_options.dart';
import 'package:beninconnect/features/services/presentation/pages/service_search/logic/service_search_controller.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/city_field.dart';
import 'package:beninconnect/shared/widgets/search_field.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:beninconnect/shared/widgets/select_field.dart';
import 'package:beninconnect/shared/widgets/toggle_chip.dart';
import 'package:flutter/material.dart';

/// Recherche, catégorie, ville et rayon, pastilles, prix maximum, tri.
class ServiceFiltersPanel extends StatelessWidget {
  const ServiceFiltersPanel({
    super.key,
    required this.filter,
    required this.categories,
    required this.search,
    required this.city,
    required this.controller,
  });

  final ServiceSearchFilter filter;
  final List<ServiceCategory> categories;
  final TextEditingController search;
  final TextEditingController city;
  final ServiceSearchController controller;

  @override
  Widget build(BuildContext context) {
    final hasCity = filter.city != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SearchField(controller: search, placeholder: 'Service, prestataire…', onChanged: controller.setQuery),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SelectField<String?>(
                      label: 'Catégorie',
                      value: filter.categoryId,
                      options: CategoryOptions.of(categories),
                      onChanged: controller.setCategory,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: city,
                      builder: (context, _) => CityField(
                        controller: city,
                        label: 'Près de',
                        placeholder: 'Partout',
                        hint: city.text.trim().isNotEmpty && Places.matchCity(city.text) == null
                            ? 'Ville non reconnue : choisissez une suggestion.'
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              if (hasCity)
                for (final km in ServiceFilters.radii)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ToggleChip(
                      label: '$km km',
                      selected: filter.radiusKm == km,
                      onTap: () => controller.setRadius(km),
                    ),
                  ),
              ToggleChip(
                label: 'À domicile',
                icon: Icons.home_outlined,
                selected: filter.atHome,
                onTap: controller.toggleAtHome,
              ),
              const SizedBox(width: 8),
              ToggleChip(
                label: 'Pro vérifiés',
                icon: Icons.verified_outlined,
                selected: filter.verifiedOnly,
                onTap: controller.toggleVerified,
              ),
              const SizedBox(width: 8),
              ToggleChip(label: '4★ et plus', selected: filter.minRating4, onTap: controller.toggleMinRating),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SelectField<int?>(
                label: 'Prix maximum',
                value: filter.priceMax,
                options: [
                  for (final max in ServiceFilters.priceMaxima)
                    SelectOption(value: max, label: max == null ? 'Tous les prix' : '$max € ou moins'),
                ],
                onChanged: controller.setPriceMax,
              ),
              SegmentedControl<ServiceSort>(
                value: filter.effectiveSort,
                options: [
                  for (final sort in ServiceSort.values)
                    if (sort != ServiceSort.distance || hasCity) SelectOption(value: sort, label: sort.label),
                ],
                onChanged: controller.setSort,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
