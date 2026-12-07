import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/services/di/services_providers.dart';
import 'package:beninconnect/features/services/domain/entities/request_action.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_status.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/controllers/service_providers.dart';
import 'package:beninconnect/features/services/presentation/pages/service_requests/logic/service_requests_provider.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Actions sur une demande : confirmation, envoi, message, rechargement.
abstract final class RequestActionsFlow {
  static Future<void> accept(WidgetRef ref, ServiceRequestItem r) => _respond(ref, r, RequestAction.accept);

  static Future<void> decline(BuildContext context, WidgetRef ref, ServiceRequestItem r) async {
    // Motif : texte, '' (sans motif) ou null (fermé).
    final reason = await ActionSheet.show<String>(
      context,
      title: 'Refuser cette demande',
      message: 'Le client sera prévenu.',
      actions: [
        for (final reason in ServiceTexts.declineReasons) SheetAction(value: reason, label: reason),
        const SheetAction(value: '', label: 'Refuser sans motif', destructive: true),
      ],
    );
    if (reason == null) return;
    await _respond(ref, r, RequestAction.decline, reason: reason.isEmpty ? null : reason);
  }

  static Future<void> complete(BuildContext context, WidgetRef ref, ServiceRequestItem r) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Prestation terminée ?',
      message: r.isProvider ? 'Le client pourra laisser un avis.' : 'Vous pourrez ensuite laisser un avis.',
      confirmLabel: 'Confirmer',
    );
    if (confirmed) await _respond(ref, r, RequestAction.complete);
  }

  static Future<void> cancel(BuildContext context, WidgetRef ref, ServiceRequestItem r) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Annuler la demande ?',
      message: 'Le prestataire sera prévenu.',
      confirmLabel: 'Annuler la demande',
      destructive: true,
    );
    if (confirmed) await _respond(ref, r, RequestAction.cancel);
  }

  /// Ouvre la discussion ; le prestataire marque d'abord la demande comme vue.
  static Future<void> openConversation(BuildContext context, WidgetRef ref, ServiceRequestItem r) async {
    final conversationId = r.conversationId;
    if (conversationId == null) return;
    if (r.isProvider && r.status == ServiceRequestStatus.sent) {
      try {
        await ref.read(markServiceRequestViewedProvider)(r.id);
        ref.invalidate(serviceRequestsProvider(true));
      } catch (_) {
        // Sans effet sur l'ouverture de la discussion.
      }
    }
    if (context.mounted) await context.push(AppRoutes.conversation(conversationId));
  }

  static Future<void> _respond(WidgetRef ref, ServiceRequestItem r, RequestAction action, {String? reason}) async {
    try {
      await ref.read(respondServiceRequestProvider)(r.id, action, reason: reason);
      ref
        ..invalidate(serviceRequestsProvider(r.isProvider))
        ..invalidate(providerDetailProvider(r.providerId));
      AppToast.show(ServiceTexts.actionDone(action), kind: ToastKind.success);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    }
  }
}
