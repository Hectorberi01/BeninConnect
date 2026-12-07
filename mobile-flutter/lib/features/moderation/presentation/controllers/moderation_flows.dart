import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/moderation/di/moderation_providers.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_reason.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Parcours de signalement et de blocage (choix, confirmation, envoi, message).
abstract final class ModerationFlows {
  static Future<void> report(BuildContext context, WidgetRef ref, ReportTarget target, String id) async {
    final reason = await ActionSheet.show<ReportReason>(
      context,
      title: target.title,
      message: 'Pourquoi signalez-vous ce contenu ?',
      actions: [for (final r in ReportReason.values) SheetAction(value: r, label: r.label)],
    );
    if (reason == null) return;
    try {
      await ref.read(reportContentProvider)(target, id, reason);
      AppToast.show('Merci. Notre équipe de modération va examiner ce signalement.', kind: ToastKind.success);
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
    }
  }

  /// Vrai si le membre est bloqué ; ses publications disparaissent des écrans ouverts.
  static Future<bool> block(BuildContext context, WidgetRef ref, User member) async {
    final name = member.displayName;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Bloquer $name ?',
      message: 'Vous ne verrez plus ses publications ni ses commentaires, et vous ne pourrez plus '
          'échanger de messages. Cette personne ne sera pas prévenue.',
      confirmLabel: 'Bloquer',
      destructive: true,
    );
    if (!confirmed) return false;
    try {
      await ref.read(blockMemberProvider)(member.id);
      ref.read(postEventBusProvider).emit(AuthorHidden(member.id));
      AppToast.show('$name est bloqué(e).', kind: ToastKind.success);
      return true;
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
      return false;
    }
  }

  /// Vrai si le membre est débloqué.
  static Future<bool> unblock(BuildContext context, WidgetRef ref, User member) async {
    final name = member.displayName;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Débloquer $name ?',
      message: 'Vous verrez de nouveau ses publications et pourrez échanger des messages.',
      confirmLabel: 'Débloquer',
    );
    if (!confirmed) return false;
    try {
      await ref.read(unblockMemberProvider)(member.id);
      AppToast.show('$name est débloqué(e).', kind: ToastKind.success);
      return true;
    } catch (error) {
      AppToast.show(AppException.messageOf(error), kind: ToastKind.error);
      return false;
    }
  }
}
