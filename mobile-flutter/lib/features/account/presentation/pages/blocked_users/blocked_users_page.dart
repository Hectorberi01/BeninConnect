import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/account/presentation/pages/blocked_users/logic/blocked_users_controller.dart';
import 'package:beninconnect/features/account/presentation/pages/blocked_users/widgets/blocked_user_tile.dart';
import 'package:beninconnect/features/moderation/presentation/controllers/moderation_flows.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Paramètres › Utilisateurs bloqués.
class BlockedUsersPage extends ConsumerWidget {
  const BlockedUsersPage({super.key});

  Future<void> _unblock(BuildContext context, WidgetRef ref, User user) async {
    if (await ModerationFlows.unblock(context, ref, user)) {
      ref.read(blockedUsersControllerProvider.notifier).removed(user.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(blockedUsersControllerProvider);
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Utilisateurs bloqués'),
            Expanded(
              child: switch (users) {
                AsyncData(value: []) => const Center(
                    child: EmptyStateView(
                      icon: Icons.person_off_outlined,
                      title: 'Aucun membre bloqué',
                      message: "Pour bloquer un membre, utilisez le menu ⋯ d'une publication ou son profil.",
                    ),
                  ),
                AsyncData(:final value) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: MutedText(
                          'Vous ne voyez pas leurs publications et ne pouvez pas échanger de messages avec eux.',
                        ),
                      ),
                      for (final user in value)
                        BlockedUserTile(user: user, onUnblock: () => _unblock(context, ref, user)),
                    ],
                  ),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(blockedUsersControllerProvider),
                    ),
                  ),
                _ => const LoadingView(),
              },
            ),
          ],
        ),
      ),
    );
  }
}
