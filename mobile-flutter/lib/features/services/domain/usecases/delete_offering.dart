import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class DeleteOffering {
  const DeleteOffering(this._r);

  final ServicesRepository _r;

  Future<void> call(String id) => _r.deleteOffering(id);
}
