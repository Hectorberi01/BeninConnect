import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';

/// Choix du formulaire de trajet hors champs texte.
class TripFormState {
  const TripFormState({
    this.step = 0,
    this.departureDate,
    this.categories = const [ParcelCategory.documents, ParcelCategory.clothes],
    this.currency = TripCurrency.eur,
    this.rulesAccepted = false,
    this.saving = false,
  });

  /// 0 : itinéraire ; 1 : conditions.
  final int step;
  final DateTime? departureDate;
  final List<ParcelCategory> categories;
  final TripCurrency currency;

  /// Règles lues (vérifier chaque colis).
  final bool rulesAccepted;
  final bool saving;

  TripFormState copyWith({
    int? step,
    DateTime? departureDate,
    List<ParcelCategory>? categories,
    TripCurrency? currency,
    bool? rulesAccepted,
    bool? saving,
  }) =>
      TripFormState(
        step: step ?? this.step,
        departureDate: departureDate ?? this.departureDate,
        categories: categories ?? this.categories,
        currency: currency ?? this.currency,
        rulesAccepted: rulesAccepted ?? this.rulesAccepted,
        saving: saving ?? this.saving,
      );
}
