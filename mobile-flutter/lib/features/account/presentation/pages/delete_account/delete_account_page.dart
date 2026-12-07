import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/core/ui/confirm_dialog.dart';
import 'package:beninconnect/features/account/presentation/pages/delete_account/logic/delete_account_controller.dart';
import 'package:beninconnect/features/account/presentation/pages/delete_account/widgets/erased_data_list.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_password_field.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Suppression définitive du compte (exigée par l'App Store et Google Play).
class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final controller = ref.read(deleteAccountControllerProvider.notifier);
    if (!controller.checkPassword(_password.text)) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Supprimer définitivement votre compte ?',
      message: 'Cette action est irréversible.',
      confirmLabel: 'Supprimer',
      destructive: true,
    );
    if (!confirmed) return;
    if (await controller.delete(_password.text)) {
      AppToast.show('Votre compte a été supprimé.', kind: ToastKind.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(deleteAccountControllerProvider);
    final colors = context.colors;
    return Scaffold(
      body: ScreenBackground(
        child: FormScrollView(
          header: const ScreenHeader(title: 'Supprimer mon compte'),
          children: [
            Row(
              children: [
                Icon(Icons.error_outline, size: 26, color: colors.error),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('Cette action est définitive', style: AppTextStyles.h3.copyWith(color: colors.text)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const MutedText('Les données suivantes seront effacées et ne pourront pas être récupérées :'),
            const SizedBox(height: 12),
            const ErasedDataList(),
            const SizedBox(height: 16),
            AppPasswordField(
              controller: _password,
              label: 'Mot de passe',
              placeholder: 'Confirmez avec votre mot de passe',
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
            FormErrorBanner(message: state.error),
            AppButton(
              label: 'Supprimer définitivement mon compte',
              icon: Icons.delete_outline,
              kind: AppButtonKind.danger,
              loading: state.isDeleting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
