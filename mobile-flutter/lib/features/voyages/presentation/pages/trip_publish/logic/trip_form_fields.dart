import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyages_info.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_form_rules.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/logic/trip_form_state.dart';
import 'package:flutter/widgets.dart';

/// Champs texte du trajet, erreurs et trajet à enregistrer.
class TripFormFields {
  TripFormFields({TripDetail? existing})
      : fromCity = TextEditingController(text: existing?.trip.fromCity ?? ''),
        fromCountry = TextEditingController(text: existing == null ? '' : Places.countryName(existing.trip.fromCountry)),
        toCity = TextEditingController(text: existing?.trip.toCity ?? ''),
        toCountry = TextEditingController(text: existing == null ? '' : Places.countryName(existing.trip.toCountry)),
        capacity = TextEditingController(text: existing == null ? '' : _number(existing.trip.capacityKg)),
        price = TextEditingController(text: existing?.trip.pricePerKg == null ? '' : _number(existing!.trip.pricePerKg!)),
        zones = TextEditingController(text: existing?.dropOffZones ?? ''),
        notes = TextEditingController(text: existing?.notes ?? '');

  final TextEditingController fromCity;
  final TextEditingController fromCountry;
  final TextEditingController toCity;
  final TextEditingController toCountry;
  final TextEditingController capacity;
  final TextEditingController price;
  final TextEditingController zones;
  final TextEditingController notes;

  static String _number(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString().replaceAll('.', ',');

  List<TextEditingController> get _all => [fromCity, fromCountry, toCity, toCountry, capacity, price, zones, notes];

  Listenable get listenable => Listenable.merge(_all);

  String? get fromCode => Places.countryCode(fromCountry.text);

  String? get toCode => Places.countryCode(toCountry.text);

  bool get sameCity => TripFormRules.sameCity(
        fromCity: fromCity.text,
        toCity: toCity.text,
        fromCountry: fromCode,
        toCountry: toCode,
      );

  double? get capacityKg => TripFormRules.parseNumber(capacity.text);

  String? capacityError(VoyagesInfo? info) => capacity.text.trim().isEmpty
      ? null
      : TripFormRules.capacityError(capacityKg ?? -1, maxKg: info?.maxCapacityKg ?? 100);

  String? dateError(TripFormState s, VoyagesInfo? info) =>
      TripFormRules.dateError(s.departureDate, maxDays: info?.maxDaysAhead ?? 90);

  bool routeValid(TripFormState s, VoyagesInfo? info) =>
      TripFormRules.cityValid(fromCity.text) &&
      TripFormRules.cityValid(toCity.text) &&
      fromCode != null &&
      toCode != null &&
      !sameCity &&
      s.departureDate != null &&
      dateError(s, info) == null &&
      (capacityKg ?? 0) > 0 &&
      capacityError(info) == null;

  bool conditionsValid(TripFormState s) =>
      s.categories.isNotEmpty && TripFormRules.priceError(price.text) == null && s.rulesAccepted;

  /// Null si l'itinéraire est incomplet.
  TripInput? toInput(TripFormState s) {
    final from = fromCode;
    final to = toCode;
    final date = s.departureDate;
    final kg = capacityKg;
    if (from == null || to == null || date == null || kg == null) return null;
    String? opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    return TripInput(
      fromCountry: from,
      fromCity: fromCity.text.trim(),
      toCountry: to,
      toCity: toCity.text.trim(),
      departureDate: date,
      capacityKg: kg,
      pricePerKg: TripFormRules.parseNumber(price.text),
      currency: s.currency,
      acceptedCategories: s.categories,
      dropOffZones: opt(zones),
      notes: opt(notes),
    );
  }

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }
}
