import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/outcome_toast.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/document_kind.dart';
import 'package:beninconnect/features/services/presentation/controllers/my_provider_controller.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Envoi d'un justificatif : type, photo ou PDF, envoi.
abstract final class DocumentUploadFlow {
  /// onUploading : le fichier est choisi, l'envoi commence.
  static Future<void> open(BuildContext context, WidgetRef ref, {required void Function(bool) onUploading}) async {
    final kind = await ActionSheet.show<DocumentKind>(
      context,
      title: 'Quel justificatif ?',
      actions: [for (final k in DocumentKind.values) SheetAction(value: k, label: k.label)],
    );
    if (kind == null || !context.mounted) return;
    final pdf = await ActionSheet.show<bool>(
      context,
      title: 'Envoyer',
      actions: const [
        SheetAction(value: false, label: 'Photo du document', icon: Icons.photo_camera_outlined),
        SheetAction(value: true, label: 'Fichier PDF', icon: Icons.picture_as_pdf_outlined),
      ],
    );
    if (pdf == null) return;
    try {
      final file = await ref.read(pickProviderDocumentProvider)(pdf: pdf);
      if (file == null) return;
      onUploading(true);
      showOutcome(await ref.read(myProviderControllerProvider.notifier).uploadDocument(kind, file));
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    } finally {
      onUploading(false);
    }
  }
}
