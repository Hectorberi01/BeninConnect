import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Null : pas encore de profil prestataire.
class GetMyProvider {
  const GetMyProvider(this._r);

  final ServicesRepository _r;

  Future<MyProvider?> call() => _r.getMyProvider();
}
