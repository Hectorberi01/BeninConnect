import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';

/// Trajet saisi par le voyageur.
class TripInput {
  const TripInput({
    required this.fromCountry,
    required this.fromCity,
    required this.toCountry,
    required this.toCity,
    required this.departureDate,
    required this.capacityKg,
    required this.currency,
    required this.acceptedCategories,
    this.pricePerKg,
    this.dropOffZones,
    this.notes,
  });

  final String fromCountry;
  final String fromCity;
  final String toCountry;
  final String toCity;
  final DateTime departureDate;
  final double capacityKg;
  final double? pricePerKg;
  final TripCurrency currency;
  final List<ParcelCategory> acceptedCategories;
  final String? dropOffZones;
  final String? notes;
}
