import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_actions.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_menu_option.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Menu « … » d'une publication : actions de l'auteur ou des autres membres.
abstract final class PostMenuFlow {
  /// onLeave : appelé quand la publication n'est plus visible (supprimée, auteur bloqué).
  static Future<void> open(
    BuildContext context,
    WidgetRef ref, {
    required Post post,
    required User? author,
    required String currentUserId,
    VoidCallback? onLeave,
  }) async {
    final mine = post.authorId == currentUserId;
    final option = await ActionSheet.show<PostMenuOption>(
      context,
      title: 'Publication',
      actions: [
        if (mine) ...[
          post.pinnedAt == null
              ? const SheetAction(value: PostMenuOption.pin, label: 'Épingler sur mon profil', icon: Icons.push_pin_outlined)
              : const SheetAction(value: PostMenuOption.unpin, label: 'Désépingler du profil', icon: Icons.push_pin),
          const SheetAction(value: PostMenuOption.edit, label: 'Modifier la publication', icon: Icons.edit_outlined),
          const SheetAction(
            value: PostMenuOption.delete,
            label: 'Supprimer la publication',
            icon: Icons.delete_outline,
            destructive: true,
          ),
        ] else ...[
          const SheetAction(
            value: PostMenuOption.report,
            label: 'Signaler la publication',
            icon: Icons.flag_outlined,
            destructive: true,
          ),
          if (author != null)
            SheetAction(
              value: PostMenuOption.block,
              label: 'Bloquer ${author.displayName}',
              icon: Icons.block,
              destructive: true,
            ),
        ],
      ],
    );
    if (option == null || !context.mounted) return;

    final actions = ref.read(postActionsProvider);
    switch (option) {
      case PostMenuOption.pin || PostMenuOption.unpin:
        _toast(await actions.setPinned(post, pinned: option == PostMenuOption.pin));
      case PostMenuOption.edit:
        await context.push(AppRoutes.editPost(post.id));
      case PostMenuOption.delete:
        final confirmed = await ConfirmDialog.show(
          context,
          title: 'Supprimer la publication ?',
          message: "Elle sera définitivement supprimée, avec ses commentaires et ses j'aime.",
          confirmLabel: 'Supprimer',
          destructive: true,
        );
        if (!confirmed) return;
        final outcome = await actions.delete(post);
        _toast(outcome);
        if (outcome.isSuccess) onLeave?.call();
      case PostMenuOption.report:
        await ModerationFlows.report(context, ref, ReportTarget.post, post.id);
      case PostMenuOption.block:
        if (await ModerationFlows.block(context, ref, author!)) onLeave?.call();
    }
  }

  static void _toast(ActionOutcome outcome) =>
      AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
}
