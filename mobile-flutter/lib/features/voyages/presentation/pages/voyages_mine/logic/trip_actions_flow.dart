import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Annulation d'un de mes trajets.
abstract final class TripActionsFlow {
  static Future<void> cancel(BuildContext context, WidgetRef ref, String tripId) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Annuler ce trajet ?',
      message: 'Les réservations en cours seront annulées et les expéditeurs prévenus.',
      confirmLabel: 'Annuler le trajet',
      destructive: true,
    );
    if (!confirmed) return;
    await runVoyageAction(
      ref,
      () => ref.read(cancelTripProvider)(tripId),
      success: 'Trajet annulé : vos expéditeurs sont prévenus.',
    );
  }
}
