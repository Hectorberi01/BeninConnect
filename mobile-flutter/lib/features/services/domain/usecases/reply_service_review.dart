import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Une seule réponse par avis.
class ReplyServiceReview {
  const ReplyServiceReview(this._r);

  final ServicesRepository _r;

  Future<void> call(String reviewId, String reply) => _r.replyToReview(reviewId, reply);
}
