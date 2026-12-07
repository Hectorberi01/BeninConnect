import 'package:beninconnect/features/voyages/domain/entities/voyages_info.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetVoyagesInfo {
  const GetVoyagesInfo(this._r);

  final VoyagesRepository _r;

  Future<VoyagesInfo> call() => _r.getInfo();
}
