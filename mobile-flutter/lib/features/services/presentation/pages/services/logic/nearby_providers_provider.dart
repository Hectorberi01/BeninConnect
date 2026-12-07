import 'package:beninconnect/features/places/domain/entities/city.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/features/services/domain/rules/service_filters.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 6 prestataires près de la ville (ou partout si null).
final nearbyProvidersProvider = FutureProvider.autoDispose.family<List<ProviderCard>, City?>((ref, city) async {
  final filter = ServiceSearchFilter(city: city, radiusKm: ServiceFilters.nearbyRadiusKm);
  final page = await ref.watch(searchProvidersProvider)(filter);
  return page.items.take(6).toList();
});
