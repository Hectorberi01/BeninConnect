import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';
import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/domain/entities/services_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Catégories (arbre à deux niveaux), gardées pendant la session.
final serviceCategoriesProvider = FutureProvider<List<ServiceCategory>>(
  (ref) => ref.watch(getServiceCategoriesProvider)(),
);

/// Textes d'information du serveur, gardés pendant la session.
final servicesInfoProvider = FutureProvider<ServicesInfo>((ref) => ref.watch(getServicesInfoProvider)());

final providerDetailProvider = FutureProvider.autoDispose.family<ProviderDetail, String>(
  (ref, id) => ref.watch(getProviderProvider)(id),
);

final favoriteProvidersProvider = FutureProvider.autoDispose<List<ProviderCard>>(
  (ref) => ref.watch(getFavoriteProvidersProvider)(),
);
