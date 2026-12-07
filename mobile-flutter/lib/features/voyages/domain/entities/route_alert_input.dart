import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';

/// Nouvelle alerte (pays de départ et d'arrivée obligatoires).
class RouteAlertInput {
  const RouteAlertInput({required this.from, required this.to, this.before});

  final TripPlace from;
  final TripPlace to;
  final DateTime? before;
}
