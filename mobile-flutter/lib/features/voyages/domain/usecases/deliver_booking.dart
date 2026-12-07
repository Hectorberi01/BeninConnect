import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

/// Le voyageur saisit le code du destinataire.
class DeliverBooking {
  const DeliverBooking(this._r);

  final VoyagesRepository _r;

  Future<Booking> call(String bookingId, String code) => _r.deliver(bookingId, code);
}
