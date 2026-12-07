import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class DeleteProviderDocument {
  const DeleteProviderDocument(this._r);

  final ServicesRepository _r;

  Future<void> call(String id) => _r.deleteDocument(id);
}
