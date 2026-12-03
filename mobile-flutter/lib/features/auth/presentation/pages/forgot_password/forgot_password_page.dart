import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_field.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/widgets/forgot_password_code_step.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/widgets/forgot_password_email_step.dart';
import 'package:beninconnect/features/auth/presentation/pages/forgot_password/widgets/forgot_password_intro.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:beninconnect/shared/widgets/screen_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Mot de passe oublié (email, puis code et nouveau mot de passe).
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  ForgotPasswordController get _controller => ref.read(forgotPasswordControllerProvider.notifier);

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _reset() async {
    final done = await _controller.reset(
      email: _email.text.trim(),
      code: _code.text,
      password: _password.text,
      confirmation: _confirmation.text,
    );
    if (done) AppToast.show('Mot de passe modifié. Bienvenue !', kind: ToastKind.success);
  }

  Future<void> _resend() async {
    final outcome = await _controller.resendCode(_email.text);
    AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.info : ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(forgotPasswordControllerProvider);
    final onCodeStep = state.step == ForgotPasswordStep.code;

    return Scaffold(
      body: ScreenBackground(
        child: AutofillGroup(
          child: FormScrollView(
            header: ScreenHeader(
              title: 'Mot de passe oublié',
              onBack: onCodeStep ? _controller.backToEmailStep : null,
            ),
            children: [
              ForgotPasswordIntro(step: state.step, email: _email.text.trim()),
              if (onCodeStep)
                ForgotPasswordCodeStep(
                  state: state,
                  codeController: _code,
                  passwordController: _password,
                  confirmationController: _confirmation,
                  onReset: _reset,
                  onResend: _resend,
                )
              else
                ForgotPasswordEmailStep(
                  emailController: _email,
                  emailError: state.errorOf(ForgotPasswordField.email),
                  isSubmitting: state.isSubmitting,
                  onSend: () => _controller.sendCode(_email.text),
                  onBackToLogin: () => context.canPop() ? context.pop() : context.go(AppRoutes.login),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
