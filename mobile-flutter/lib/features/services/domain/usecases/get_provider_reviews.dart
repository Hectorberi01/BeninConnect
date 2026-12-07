import 'package:beninconnect/features/services/domain/entities/review_page.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class GetProviderReviews {
  const GetProviderReviews(this._r);

  final ServicesRepository _r;

  Future<ReviewPage> call(String providerId, {String? cursor}) => _r.getReviews(providerId, cursor: cursor);
}
