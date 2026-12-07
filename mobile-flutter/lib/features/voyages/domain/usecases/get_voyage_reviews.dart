import 'package:beninconnect/features/voyages/domain/entities/voyage_review_page.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetVoyageReviews {
  const GetVoyageReviews(this._r);

  final VoyagesRepository _r;

  Future<VoyageReviewPage> call(String userId) => _r.getReviews(userId);
}
