import 'package:beninconnect/features/voyages/domain/entities/trip_page.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_search_filter.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class SearchTrips {
  const SearchTrips(this._r);

  final VoyagesRepository _r;

  Future<TripPage> call(TripSearchFilter filter, {String? cursor}) => _r.search(filter, cursor: cursor);
}
