import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';

/// Recherche de trajets ; null : pas de filtre.
class TripSearchFilter {
  const TripSearchFilter({this.from, this.to, this.before, this.category});

  final TripPlace? from;
  final TripPlace? to;
  final DateTime? before;
  final ParcelCategory? category;

  /// Une alerte demande les deux pays.
  bool get canCreateAlert => (from?.country.isNotEmpty ?? false) && (to?.country.isNotEmpty ?? false);

  TripSearchFilter copyWith({
    TripPlace? Function()? from,
    TripPlace? Function()? to,
    DateTime? Function()? before,
    ParcelCategory? Function()? category,
  }) =>
      TripSearchFilter(
        from: from == null ? this.from : from(),
        to: to == null ? this.to : to(),
        before: before == null ? this.before : before(),
        category: category == null ? this.category : category(),
      );
}
