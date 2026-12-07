import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetVoyagesEnabled {
  const GetVoyagesEnabled(this._repository);

  final VoyagesRepository _repository;

  Future<bool> call() => _repository.isEnabled();
}
