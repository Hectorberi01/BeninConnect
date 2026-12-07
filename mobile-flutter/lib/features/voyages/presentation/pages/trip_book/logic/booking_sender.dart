import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_input.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_action.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Envoi de la demande de réservation ; vrai si elle part.
abstract final class BookingSender {
  static Future<bool> send(WidgetRef ref, String tripId, BookingInput input) => runVoyageAction(
        ref,
        () => ref.read(requestBookingProvider)(tripId, input),
        success: 'Demande envoyée au voyageur.',
      );
}
