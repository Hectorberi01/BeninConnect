import 'package:beninconnect/features/places/domain/entities/city.dart';
import 'package:beninconnect/features/services/domain/entities/service_sort.dart';

/// Critères de recherche de prestataires ; null : pas de filtre.
class ServiceSearchFilter {
  const ServiceSearchFilter({
    this.categoryId,
    this.query,
    this.city,
    this.radiusKm = 25,
    this.atHome = false,
    this.verifiedOnly = false,
    this.minRating4 = false,
    this.priceMax,
    this.sort = ServiceSort.relevance,
  });

  final String? categoryId;
  final String? query;

  /// Ville de la liste : sa position sert à la recherche par distance.
  final City? city;
  final int radiusKm;
  final bool atHome;
  final bool verifiedOnly;

  /// 4 étoiles et plus.
  final bool minRating4;
  final int? priceMax;
  final ServiceSort sort;

  /// Le tri par distance demande une ville.
  ServiceSort get effectiveSort => sort == ServiceSort.distance && city == null ? ServiceSort.relevance : sort;

  ServiceSearchFilter copyWith({
    String? Function()? categoryId,
    String? Function()? query,
    City? Function()? city,
    int? radiusKm,
    bool? atHome,
    bool? verifiedOnly,
    bool? minRating4,
    int? Function()? priceMax,
    ServiceSort? sort,
  }) =>
      ServiceSearchFilter(
        categoryId: categoryId == null ? this.categoryId : categoryId(),
        query: query == null ? this.query : query(),
        city: city == null ? this.city : city(),
        radiusKm: radiusKm ?? this.radiusKm,
        atHome: atHome ?? this.atHome,
        verifiedOnly: verifiedOnly ?? this.verifiedOnly,
        minRating4: minRating4 ?? this.minRating4,
        priceMax: priceMax == null ? this.priceMax : priceMax(),
        sort: sort ?? this.sort,
      );
}
