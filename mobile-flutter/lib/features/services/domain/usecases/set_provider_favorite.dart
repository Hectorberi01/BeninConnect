import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class SetProviderFavorite {
  const SetProviderFavorite(this._r);

  final ServicesRepository _r;

  Future<void> call(String providerId, {required bool favorite}) => _r.setFavorite(providerId, favorite: favorite);
}
