import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/jobs/di/jobs_providers.dart';
import 'package:beninconnect/features/jobs/domain/rules/job_texts.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signalement d'une offre : motif, envoi, message.
abstract final class JobReportFlow {
  /// Vrai si le signalement est envoyé.
  static Future<bool> open(BuildContext context, WidgetRef ref, String jobId) async {
    final reason = await ActionSheet.show<String>(
      context,
      title: 'Signaler cette offre',
      message: 'Que se passe-t-il avec cette offre ?',
      actions: [for (final r in JobTexts.reportReasons) SheetAction(value: r, label: r)],
    );
    if (reason == null) return false;
    try {
      await ref.read(reportJobOfferProvider)(jobId, reason);
      AppToast.show('Merci. Notre équipe va vérifier cette offre.', kind: ToastKind.success);
      return true;
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
      return false;
    }
  }
}
