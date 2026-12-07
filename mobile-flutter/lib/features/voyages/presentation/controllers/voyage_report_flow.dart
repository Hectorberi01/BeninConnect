import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_report_target.dart';
import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signalement d'un trajet, d'une réservation ou d'un avis : motif, envoi, message.
abstract final class VoyageReportFlow {
  static Future<void> open(BuildContext context, WidgetRef ref, {required VoyageReportTarget target, required String id}) async {
    final reason = await ActionSheet.show<String>(
      context,
      title: switch (target) {
        VoyageReportTarget.trip => 'Signaler ce trajet',
        VoyageReportTarget.booking => 'Signaler cette réservation',
        VoyageReportTarget.review => 'Signaler cet avis',
      },
      message: 'Que se passe-t-il ?',
      actions: [for (final r in VoyageTexts.reportReasons) SheetAction(value: r, label: r)],
    );
    if (reason == null) return;
    try {
      await ref.read(reportVoyageProvider)(target, id, reason);
      AppToast.show('Merci, l’équipe va examiner ce signalement.', kind: ToastKind.success);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    }
  }
}
