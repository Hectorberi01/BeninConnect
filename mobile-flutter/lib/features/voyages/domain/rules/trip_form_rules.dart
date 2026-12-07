import 'package:beninconnect/features/places/domain/rules/place_text.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';

/// Publication d'un trajet (2 étapes : itinéraire puis conditions).
abstract final class TripFormRules {
  static const maxZones = 300;
  static const maxNotes = 1000;
  static const minCapacityKg = 0.5;

  static bool cityValid(String city) => city.trim().length >= 2 && city.trim().length <= 80;

  static bool sameCity({required String fromCity, required String toCity, String? fromCountry, String? toCountry}) =>
      fromCity.trim().isNotEmpty &&
      fromCountry == toCountry &&
      PlaceText.normalize(fromCity) == PlaceText.normalize(toCity);

  /// Entre aujourd'hui et dans maxDays jours.
  static String? dateError(DateTime? date, {required int maxDays, DateTime? now}) {
    if (date == null) return null;
    final today = TripDay.today(now: now);
    return date.isBefore(today) || date.isAfter(today.add(Duration(days: maxDays)))
        ? 'Une date entre aujourd’hui et dans $maxDays jours.'
        : null;
  }

  static String? capacityError(double? kg, {required double maxKg}) {
    if (kg == null) return null;
    return kg >= minCapacityKg && kg <= maxKg ? null : 'Entre 0,5 et ${maxKg.toInt()} kg.';
  }

  /// Prix vide accepté (à convenir) ; sinon positif ou nul.
  static String? priceError(String text) {
    if (text.trim().isEmpty) return null;
    final value = parseNumber(text);
    return value != null && value >= 0 ? null : 'Prix invalide.';
  }

  /// « 3,5 » → 3.5 ; null si vide ou invalide.
  static double? parseNumber(String text) => double.tryParse(text.trim().replaceAll(',', '.'));
}
