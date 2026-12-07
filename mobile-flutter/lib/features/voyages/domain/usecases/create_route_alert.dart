import 'package:beninconnect/features/voyages/domain/entities/route_alert.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class CreateRouteAlert {
  const CreateRouteAlert(this._r);

  final VoyagesRepository _r;

  Future<RouteAlert> call(RouteAlertInput input) => _r.createAlert(input);
}
