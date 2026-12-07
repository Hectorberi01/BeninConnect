import 'package:beninconnect/features/places/domain/rules/places.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_action.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_place.dart';

/// Textes des voyages.
abstract final class VoyageTexts {
  /// 3.5 → « 3,5 kg ».
  static String kg(double value) {
    final rounded = (value * 10).round() / 10;
    final text = rounded == rounded.roundToDouble() ? rounded.toInt().toString() : rounded.toString().replaceAll('.', ',');
    return '$text kg';
  }

  /// « 10 €/kg », « Gratuit », « Prix à convenir ».
  static String price(double? pricePerKg, TripCurrency currency) {
    if (pricePerKg == null) return 'Prix à convenir';
    if (pricePerKg == 0) return 'Gratuit';
    final value = pricePerKg == pricePerKg.roundToDouble()
        ? pricePerKg.toInt().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ')
        : pricePerKg.toString().replaceAll('.', ',');
    return '$value ${currency == TripCurrency.xof ? 'FCFA' : '€'}/kg';
  }

  /// « Cotonou (Bénin) » ou « Bénin : toutes les villes ».
  static String place(TripPlace p) =>
      p.city != null ? '${p.city} (${Places.countryName(p.country)})' : '${Places.countryName(p.country)} : toutes les villes';

  /// « France → Bénin ».
  static String countries(String from, String to) => '${Places.countryName(from)} → ${Places.countryName(to)}';

  static String prohibited(List<String> items) => 'Objets interdits : ${items.join(', ').toLowerCase()}.';

  static String plural(int count, String singular, String pluralForm) => '$count ${count > 1 ? pluralForm : singular}';

  static String actionDone(BookingAction action) => switch (action) {
        BookingAction.accept => 'Réservation acceptée : la conversation est ouverte.',
        BookingAction.decline => 'Réservation refusée.',
        BookingAction.cancel => 'Réservation annulée.',
      };

  static const reportReasons = ['Annonce suspecte ou arnaque', 'Objets interdits', 'Comportement inapproprié', 'Autre raison'];

  static const declineReasons = ['Plus assez de place', 'Ce type de colis ne me convient pas'];

  static const disputeReasons = [
    'Colis non remis ou non livré',
    'Contenu différent de l’annonce',
    'L’autre membre ne répond plus',
    'Autre problème',
  ];

  static const ratingLabels = ['Touchez une étoile', 'Très décevant', 'Décevant', 'Correct', 'Bien', 'Excellent'];
}
