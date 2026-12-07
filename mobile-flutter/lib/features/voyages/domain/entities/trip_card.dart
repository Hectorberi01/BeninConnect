import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_status.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_person.dart';

/// Trajet dans une liste.
class TripCard {
  const TripCard({
    required this.id,
    required this.traveler,
    required this.fromCountry,
    required this.fromCity,
    required this.toCountry,
    required this.toCity,
    required this.departureDate,
    required this.capacityKg,
    required this.remainingKg,
    required this.currency,
    required this.acceptedCategories,
    required this.status,
    required this.travelerRating,
    required this.travelerReviewCount,
    required this.trustedTraveler,
    required this.isMine,
    this.pricePerKg,
  });

  final String id;
  final VoyagePerson traveler;

  /// Codes à 2 lettres.
  final String fromCountry;
  final String fromCity;
  final String toCountry;
  final String toCity;

  /// Jour local (sans heure).
  final DateTime departureDate;
  final double capacityKg;
  final double remainingKg;

  /// Null : à convenir ; 0 : gratuit.
  final double? pricePerKg;
  final TripCurrency currency;
  final List<ParcelCategory> acceptedCategories;
  final TripStatus status;
  final double travelerRating;
  final int travelerReviewCount;
  final bool trustedTraveler;
  final bool isMine;

  bool get isActive => status == TripStatus.open || status == TripStatus.full;
}
