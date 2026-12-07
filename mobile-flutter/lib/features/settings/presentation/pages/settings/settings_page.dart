import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/app_info/app_version_provider.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/core/ui/info_dialog.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/account/domain/entities/privacy_settings.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversation_launcher.dart';
import 'package:beninconnect/features/preferences/domain/entities/app_preferences.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/logic/privacy_controller.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/logic/settings_texts.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/widgets/notifications_section.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/widgets/privacy_section.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/widgets/settings_account_card.dart';
import 'package:beninconnect/features/settings/presentation/pages/settings/widgets/settings_group.dart';
import 'package:beninconnect/shared/models/select_option.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_list_row.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Paramètres : apparence, confidentialité, notifications, compte.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const _themes = [
    SelectOption(value: ThemePreference.light, label: 'Clair'),
    SelectOption(value: ThemePreference.dark, label: 'Sombre'),
    SelectOption(value: ThemePreference.system, label: 'Système'),
  ];

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Se déconnecter ?',
      message: "Vous reviendrez à l'écran de connexion.",
      confirmLabel: 'Se déconnecter',
      destructive: true,
    );
    if (confirmed) await ref.read(sessionControllerProvider.notifier).signOut();
  }

  Future<void> _changePrivacy(WidgetRef ref, PrivacySettings Function(PrivacySettings) edit) async {
    final error = await ref.read(privacyControllerProvider.notifier).change(edit);
    if (error != null) AppToast.show(error, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    if (me == null) return const SizedBox.shrink();
    final preferences = ref.watch(preferencesControllerProvider);
    final preferencesController = ref.read(preferencesControllerProvider.notifier);
    final privacy = ref.watch(privacyControllerProvider);
    final version = ref.watch(appVersionProvider).value ?? '';
    final colors = context.colors;

    return Scaffold(
      body: ScreenBackground(
        child: Column(
          children: [
            const ScreenHeader(title: 'Paramètres'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.paddingOf(context).bottom + 32),
                children: [
                  SettingsAccountCard(user: me, onEdit: () => context.push(AppRoutes.profileEdit)),
                  SettingsGroup(
                    title: 'Apparence',
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: SegmentedControl<ThemePreference>(
                          options: _themes,
                          value: preferences.theme,
                          onChanged: preferencesController.setTheme,
                        ),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Confidentialité',
                    children: [
                      PrivacySection(state: privacy, onChanged: (edit) => _changePrivacy(ref, edit)),
                      AppListRow(
                        icon: Icons.person_off_outlined,
                        label: 'Utilisateurs bloqués',
                        onTap: () => context.push(AppRoutes.blockedUsers),
                      ),
                      AppListRow(
                        icon: Icons.shield_outlined,
                        label: SettingsTexts.dataTitle,
                        last: true,
                        onTap: () => InfoDialog.show(
                          context,
                          title: SettingsTexts.dataTitle,
                          message: SettingsTexts.data,
                        ),
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'Notifications',
                    children: [
                      NotificationsSection(
                        value: preferences.notifications,
                        onChanged: preferencesController.setNotifications,
                      ),
                    ],
                  ),
                  SettingsGroup(
                    title: 'À propos',
                    children: [
                      AppListRow(
                        icon: Icons.support_agent,
                        label: "Contacter l'équipe BéninConnect",
                        onTap: () => ConversationLauncher.support(context, ref),
                      ),
                      AppListRow(
                        icon: Icons.info_outline,
                        label: SettingsTexts.aboutTitle,
                        value: version,
                        last: true,
                        onTap: () => InfoDialog.show(
                          context,
                          title: SettingsTexts.aboutTitle,
                          message: SettingsTexts.about(version),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Se déconnecter',
                    icon: Icons.logout,
                    kind: AppButtonKind.danger,
                    onPressed: () => _signOut(context, ref),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.deleteAccount),
                      child: Text('Supprimer mon compte', style: AppTextStyles.label.copyWith(color: colors.error)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
