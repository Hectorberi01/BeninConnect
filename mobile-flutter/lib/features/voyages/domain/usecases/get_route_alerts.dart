import 'package:beninconnect/features/voyages/domain/entities/route_alert.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetRouteAlerts {
  const GetRouteAlerts(this._r);

  final VoyagesRepository _r;

  Future<List<RouteAlert>> call() => _r.getAlerts();
}
