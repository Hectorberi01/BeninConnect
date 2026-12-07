import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_controller.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/logic/conversation_controller.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _MenuOption { profile, delete, report, block, unblock }

/// Menu ⋮ de la discussion (l'équipe BéninConnect : suppression seulement).
abstract final class ConversationMenuFlow {
  static Future<void> open(
    BuildContext context,
    WidgetRef ref, {
    required String conversationId,
    required User other,
    required bool isBlockedByMe,
  }) async {
    final name = other.displayName;
    final option = await ActionSheet.show<_MenuOption>(
      context,
      title: name,
      actions: [
        if (!other.isOfficial)
          const SheetAction(value: _MenuOption.profile, label: 'Voir le profil', icon: Icons.person_outline),
        const SheetAction(
          value: _MenuOption.delete,
          label: 'Supprimer la discussion',
          icon: Icons.delete_outline,
          destructive: true,
        ),
        if (!other.isOfficial) ...[
          const SheetAction(
            value: _MenuOption.report,
            label: 'Signaler ce membre',
            icon: Icons.flag_outlined,
            destructive: true,
          ),
          if (isBlockedByMe)
            SheetAction(value: _MenuOption.unblock, label: 'Débloquer $name', icon: Icons.person_add_alt)
          else
            SheetAction(value: _MenuOption.block, label: 'Bloquer $name', icon: Icons.block, destructive: true),
        ],
      ],
    );
    if (option == null || !context.mounted) return;
    final controller = ref.read(conversationControllerProvider(conversationId).notifier);
    switch (option) {
      case _MenuOption.profile:
        context.push(AppRoutes.user(other.id));
      case _MenuOption.delete:
        await deleteConversation(context, ref, conversationId: conversationId, other: other);
      case _MenuOption.report:
        await ModerationFlows.report(context, ref, ReportTarget.user, other.id);
      case _MenuOption.block:
        if (await ModerationFlows.block(context, ref, other)) controller.setBlocked(true);
      case _MenuOption.unblock:
        if (await ModerationFlows.unblock(context, ref, other)) controller.setBlocked(false);
    }
  }

  static Future<void> deleteConversation(
    BuildContext context,
    WidgetRef ref, {
    required String conversationId,
    required User other,
  }) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Supprimer la discussion ?',
      message: 'Elle disparaît de votre liste avec ses messages. ${other.firstName} garde son historique.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed) return;
    final error = await ref.read(conversationsControllerProvider.notifier).remove(conversationId);
    if (error != null) {
      AppToast.show(error, kind: ToastKind.error);
    } else if (context.mounted) {
      context.pop();
    }
  }
}
