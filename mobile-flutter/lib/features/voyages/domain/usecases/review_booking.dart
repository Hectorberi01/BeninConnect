import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class ReviewBooking {
  const ReviewBooking(this._r);

  final VoyagesRepository _r;

  Future<void> call(String bookingId, {required int rating, String? comment}) =>
      _r.review(bookingId, rating: rating, comment: comment);
}
