import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/parcel_category.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_currency.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_input.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/features/voyages/presentation/pages/trip_publish/logic/trip_form_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tripFormControllerProvider =
    NotifierProvider.autoDispose.family<TripFormController, TripFormState, String?>(TripFormController.new);

/// Trajet à publier (tripId null) ou à modifier : étapes, choix, enregistrement.
class TripFormController extends Notifier<TripFormState> {
  TripFormController(this.tripId);

  final String? tripId;

  @override
  TripFormState build() {
    final id = tripId;
    final existing = id == null ? null : ref.read(tripProvider(id)).value;
    if (existing == null) return const TripFormState();
    final t = existing.trip;
    return TripFormState(
      departureDate: t.departureDate,
      categories: t.acceptedCategories,
      currency: t.currency,
      rulesAccepted: true,
    );
  }

  void next() => state = state.copyWith(step: 1);

  void back() => state = state.copyWith(step: 0);

  void setDate(DateTime? day) {
    if (day != null) state = state.copyWith(departureDate: day);
  }

  void setCategories(List<ParcelCategory> value) => state = state.copyWith(categories: value);

  void setCurrency(TripCurrency value) => state = state.copyWith(currency: value);

  void setRules(bool value) => state = state.copyWith(rulesAccepted: value);

  /// Renvoie l'id du trajet enregistré, ou lève une erreur lisible.
  Future<({String? tripId, String? error})> save(TripInput input) async {
    state = state.copyWith(saving: true);
    try {
      final saved = await ref.read(saveTripProvider)(tripId, input);
      ref
        ..invalidate(tripProvider)
        ..invalidate(myTripsProvider);
      return (tripId: saved.trip.id, error: null);
    } catch (error) {
      return (tripId: null, error: AppException.messageOf(error));
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }
}
