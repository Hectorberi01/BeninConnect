import 'package:beninconnect/features/services/domain/entities/services_info.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class GetServicesInfo {
  const GetServicesInfo(this._r);

  final ServicesRepository _r;

  Future<ServicesInfo> call() => _r.getInfo();
}
