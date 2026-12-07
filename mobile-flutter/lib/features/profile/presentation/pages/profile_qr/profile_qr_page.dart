import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_qr/logic/profile_link.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile_qr/widgets/profile_qr_card.dart';
import 'package:beninconnect/features/users/presentation/controllers/user_provider.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/error_state_view.dart';
import 'package:beninconnect/shared/widgets/loading_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Code QR du profil : lien public du profil.
class ProfileQrPage extends ConsumerWidget {
  const ProfileQrPage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider(userId));
    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Code QR du profil'),
            Expanded(
              child: switch (user) {
                AsyncData(:final value) => SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        ProfileQrCard(user: value, link: ProfileLink.of(value.id)),
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'Partager le lien du profil',
                          icon: Icons.share_outlined,
                          onPressed: () => SharePlus.instance.share(ShareParams(text: ProfileLink.shareMessage(value))),
                        ),
                      ],
                    ),
                  ),
                AsyncError(:final error) => Center(
                    child: ErrorStateView(
                      message: AppException.messageOf(error),
                      onRetry: () => ref.invalidate(userProvider(userId)),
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
