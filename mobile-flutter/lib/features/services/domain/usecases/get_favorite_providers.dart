import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class GetFavoriteProviders {
  const GetFavoriteProviders(this._r);

  final ServicesRepository _r;

  Future<List<ProviderCard>> call() => _r.getFavorites();
}
