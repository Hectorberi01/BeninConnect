import 'package:beninconnect/features/voyages/domain/entities/trip_card.dart';

/// Bloc « Voyages » du profil.
class VoyageStats {
  const VoyageStats({
    required this.deliveriesAsTraveler,
    required this.shipmentsDelivered,
    required this.ratingAverage,
    required this.ratingCount,
    required this.trustedTraveler,
    required this.upcomingTrips,
  });

  final int deliveriesAsTraveler;
  final int shipmentsDelivered;
  final double ratingAverage;
  final int ratingCount;
  final bool trustedTraveler;
  final List<TripCard> upcomingTrips;

  bool get isEmpty => deliveriesAsTraveler == 0 && ratingCount == 0 && upcomingTrips.isEmpty && shipmentsDelivered == 0;
}
