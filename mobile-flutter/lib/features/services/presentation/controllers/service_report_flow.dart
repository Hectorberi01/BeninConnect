import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/service_report_target.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signalement d'un profil, d'une offre ou d'un avis : motif, envoi, message.
abstract final class ServiceReportFlow {
  static Future<void> open(
    BuildContext context,
    WidgetRef ref, {
    required ServiceReportTarget target,
    required String id,
  }) async {
    final reason = await ActionSheet.show<String>(
      context,
      title: switch (target) {
        ServiceReportTarget.profile => 'Signaler ce profil',
        ServiceReportTarget.offering => 'Signaler cette offre',
        ServiceReportTarget.review => 'Signaler cet avis',
      },
      message: 'Que se passe-t-il ?',
      actions: [for (final r in ServiceTexts.reportReasons) SheetAction(value: r, label: r)],
    );
    if (reason == null) return;
    try {
      await ref.read(reportServiceProvider)(target, id, reason);
      AppToast.show('Merci. Notre équipe va examiner ce signalement.', kind: ToastKind.success);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    }
  }
}
