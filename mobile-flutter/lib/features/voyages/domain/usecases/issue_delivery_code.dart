import 'package:beninconnect/features/voyages/domain/entities/delivery_code.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

/// Code de remise pour le destinataire (l'ancien ne fonctionne plus).
class IssueDeliveryCode {
  const IssueDeliveryCode(this._r);

  final VoyagesRepository _r;

  Future<DeliveryCode> call(String bookingId) => _r.issueDeliveryCode(bookingId);
}
