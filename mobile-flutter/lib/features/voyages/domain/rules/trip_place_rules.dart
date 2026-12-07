import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';

/// Ville et pays saisis → lieu de recherche (pays reconnu, ville d'au moins 2 lettres).
abstract final class TripPlaceRules {
  static TripPlace? of(String city, String country) {
    final code = Places.countryCode(country);
    final name = city.trim().length >= 2 ? city.trim() : null;
    if (code == null && name == null) return null;
    return TripPlace(country: code ?? '', city: name);
  }
}
