import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/features/communities/presentation/controllers/communities_controller.dart';
import 'package:beninconnect/features/communities/presentation/controllers/membership_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Appui sur le bouton d'adhésion : confirmation (quitter), action, message.
abstract final class MembershipActionRunner {
  /// Vrai si l'adhésion a changé.
  static Future<bool> run(
    BuildContext context,
    WidgetRef ref,
    Community community,
    MembershipStatus status,
  ) async {
    final action = switch (status) {
      MembershipStatus.none => MembershipAction.join,
      MembershipStatus.pending => MembershipAction.cancel,
      MembershipStatus.member => MembershipAction.leave,
      MembershipStatus.owner => null,
    };
    if (action == null) return false;

    if (action == MembershipAction.leave) {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Quitter la communauté ?',
        message: 'Vous ne verrez plus les publications réservées aux membres de « ${community.name} ».',
        confirmLabel: 'Quitter',
        destructive: true,
      );
      if (!confirmed || !context.mounted) return false;
    }

    final outcome =
        await ref.read(communitiesControllerProvider.notifier).changeMembership(community, action);
    AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.success : ToastKind.error);
    return outcome.isSuccess;
  }
}
