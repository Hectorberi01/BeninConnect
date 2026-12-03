import 'package:beninconnect/core/ui/layout_metrics.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_identity_card.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Profil (version minimale : identité et déconnexion).
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      body: ScreenBackground(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 16,
            16,
            LayoutMetrics.tabBarSpace(context),
          ),
          children: [
            ProfileIdentityCard(user: user),
            const SizedBox(height: 16),
            const MutedText(
              'Le profil complet (publications, communautés, réglages) est en cours de migration.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Se déconnecter',
              icon: Icons.logout,
              kind: AppButtonKind.danger,
              onPressed: () => ref.read(sessionControllerProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
