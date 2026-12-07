import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Création et suppression des alertes de trajet.
abstract final class RouteAlertActions {
  static Future<ActionOutcome> create(WidgetRef ref, RouteAlertInput input) async {
    try {
      await ref.read(createRouteAlertProvider)(input);
      ref.invalidate(routeAlertsProvider);
      return const ActionOutcome.success('Alerte créée : vous serez prévenu dès qu’un trajet correspond.');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }

  static Future<ActionOutcome> delete(WidgetRef ref, String id) async {
    try {
      await ref.read(deleteRouteAlertProvider)(id);
      ref.invalidate(routeAlertsProvider);
      return const ActionOutcome.success('Alerte supprimée.');
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
