import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class GetProvider {
  const GetProvider(this._r);

  final ServicesRepository _r;

  Future<ProviderDetail> call(String id) => _r.getProvider(id);
}
