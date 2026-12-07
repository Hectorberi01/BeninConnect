import 'package:beninconnect/core/ui/action_sheet.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/moderation/domain/entities/report_target.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/comment_menu_option.dart';
import 'package:beninconnect/features/posts/presentation/pages/post_detail/logic/post_detail_controller.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/sheet_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Menu « … » d'un commentaire.
abstract final class CommentMenuFlow {
  /// canPin : l'auteur de la publication, sur un commentaire d'origine.
  static Future<void> open(
    BuildContext context,
    WidgetRef ref, {
    required PostDetailController controller,
    required Comment comment,
    required User author,
    required bool canPin,
    required bool isPinned,
    required bool isMine,
  }) async {
    final option = await ActionSheet.show<CommentMenuOption>(
      context,
      title: 'Commentaire',
      actions: [
        if (canPin)
          isPinned
              ? const SheetAction(value: CommentMenuOption.unpin, label: 'Désépingler le commentaire', icon: Icons.push_pin)
              : const SheetAction(value: CommentMenuOption.pin, label: 'Épingler le commentaire', icon: Icons.push_pin_outlined),
        if (!isMine) ...[
          const SheetAction(
            value: CommentMenuOption.report,
            label: 'Signaler le commentaire',
            icon: Icons.flag_outlined,
            destructive: true,
          ),
          SheetAction(value: CommentMenuOption.block, label: 'Bloquer ${author.displayName}', icon: Icons.block, destructive: true),
        ],
      ],
    );
    if (option == null || !context.mounted) return;
    switch (option) {
      case CommentMenuOption.pin || CommentMenuOption.unpin:
        final outcome = await controller.pin(option == CommentMenuOption.pin ? comment : null);
        AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
      case CommentMenuOption.report:
        await ModerationFlows.report(context, ref, ReportTarget.comment, comment.id);
      case CommentMenuOption.block:
        if (await ModerationFlows.block(context, ref, author)) await controller.load();
    }
  }
}
