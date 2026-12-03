import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/pages/verify_email/logic/verify_email_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/verify_email/widgets/verify_email_actions.dart';
import 'package:beninconnect/shared/widgets/form_intro_header.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:beninconnect/shared/widgets/verification_code_field.dart';
import 'package:beninconnect/shared/widgets/verification_code_help.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Saisie du code de vérification reçu après l'inscription.
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({super.key, required this.email});

  final String email;

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final verified = await ref
        .read(verifyEmailControllerProvider.notifier)
        .verify(email: widget.email, code: _code.text);
    if (verified) AppToast.show('Adresse email vérifiée. Bienvenue !', kind: ToastKind.success);
  }

  Future<void> _resend() async {
    final outcome = await ref.read(verifyEmailControllerProvider.notifier).resendCode(widget.email);
    AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.info : ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(verifyEmailControllerProvider);

    return Scaffold(
      body: ScreenBackground(
        child: FormScrollView(
          header: ScreenHeader(
            title: 'Vérifier votre email',
            onBack: () => context.go(AppRoutes.loginFor(widget.email)),
          ),
          children: [
            FormIntroHeader(
              icon: Icons.mark_email_read_outlined,
              title: 'Entrez le code reçu',
              message: 'Un code à 6 chiffres a été envoyé à ${widget.email}',
            ),
            VerificationCodeField(
              controller: _code,
              label: 'Code de vérification',
              error: state.error,
              onSubmitted: (_) => _verify(),
            ),
            VerificationCodeHelp(
              demoCode: AppConfig.demoVerificationCode,
              onUseDemoCode: () => _code.text = AppConfig.demoVerificationCode ?? '',
            ),
            VerifyEmailActions(
              isSubmitting: state.isSubmitting,
              onVerify: _verify,
              onResend: _resend,
            ),
          ],
        ),
      ),
    );
  }
}
