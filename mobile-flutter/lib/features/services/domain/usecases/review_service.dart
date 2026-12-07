import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Avis vérifié, après une prestation terminée.
class ReviewService {
  const ReviewService(this._r);

  final ServicesRepository _r;

  Future<void> call(String requestId, {required int rating, String? comment}) =>
      _r.review(requestId, rating: rating, comment: comment);
}
