import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_action.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyage_action.dart';
import 'package:beninconnect/features/voyages/presentation/controllers/voyages_refresh.dart';
import 'package:beninconnect/features/voyages/presentation/pages/voyages_mine/widgets/delivery_code_dialog.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Actions sur une réservation : confirmation, envoi, message, rechargement.
abstract final class BookingActionsFlow {
  static Future<void> accept(WidgetRef ref, Booking b) => _respond(ref, b, BookingAction.accept);

  static Future<void> decline(BuildContext context, WidgetRef ref, Booking b) async {
    // '' : sans motif ; null : fermé.
    final reason = await ActionSheet.show<String>(
      context,
      title: 'Refuser cette demande',
      message: 'L’expéditeur sera prévenu.',
      actions: [
        for (final r in VoyageTexts.declineReasons) SheetAction(value: r, label: r),
        const SheetAction(value: '', label: 'Refuser sans motif', destructive: true),
      ],
    );
    if (reason == null) return;
    await _respond(ref, b, BookingAction.decline, reason: reason.isEmpty ? null : reason);
  }

  static Future<void> cancel(BuildContext context, WidgetRef ref, Booking b) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Annuler la réservation ?',
      message: 'L’autre membre sera prévenu.',
      confirmLabel: 'Annuler la réservation',
      destructive: true,
    );
    if (confirmed) await _respond(ref, b, BookingAction.cancel);
  }

  /// Code pour le destinataire ; un nouveau code invalide l'ancien.
  static Future<void> issueCode(BuildContext context, WidgetRef ref, Booking b) async {
    if (b.hasCode) {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Générer un nouveau code ?',
        message: 'L’ancien code ne fonctionnera plus.',
        confirmLabel: 'Générer',
      );
      if (!confirmed) return;
    }
    try {
      final code = await ref.read(issueDeliveryCodeProvider)(b.id);
      VoyagesRefresh.all(ref);
      if (context.mounted) await DeliveryCodeDialog.show(context, code);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    }
  }

  static Future<void> dispute(BuildContext context, WidgetRef ref, Booking b) async {
    final reason = await ActionSheet.show<String>(
      context,
      title: 'Ouvrir un litige',
      message: 'L’équipe BéninConnect examinera la situation. Les avis sont suspendus en attendant.',
      actions: [for (final r in VoyageTexts.disputeReasons) SheetAction(value: r, label: r)],
    );
    if (reason == null) return;
    await runVoyageAction(
      ref,
      () => ref.read(disputeBookingProvider)(b.id, reason),
      success: 'Litige ouvert : l’équipe va examiner la situation.',
    );
  }

  static Future<void> _respond(WidgetRef ref, Booking b, BookingAction action, {String? reason}) => runVoyageAction(
        ref,
        () => ref.read(respondBookingProvider)(b.id, action, reason: reason),
        success: VoyageTexts.actionDone(action),
      );
}
