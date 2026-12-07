import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

/// Envoi du profil en vérification.
class SubmitMyProvider {
  const SubmitMyProvider(this._r);

  final ServicesRepository _r;

  Future<MyProvider> call() => _r.submitMyProvider();
}
