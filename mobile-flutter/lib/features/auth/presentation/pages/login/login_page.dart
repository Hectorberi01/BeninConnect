import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/logic/login_controller.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/widgets/api_environment_label.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/widgets/demo_account_box.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/widgets/login_brand_header.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/widgets/login_credentials_fields.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/widgets/login_options_row.dart';
import 'package:beninconnect/features/auth/presentation/pages/login/widgets/register_prompt.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/form_error_banner.dart';
import 'package:beninconnect/shared/widgets/form_scroll_view.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Connexion.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.initialEmail = ''});

  final String initialEmail;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => ref
      .read(loginControllerProvider.notifier)
      .submit(email: _email.text, password: _password.text);

  void _fillDemoAccount() {
    _email.text = AppConfig.demoEmail;
    _password.text = AppConfig.demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);

    return Scaffold(
      body: ScreenBackground(
        child: AutofillGroup(
          child: FormScrollView(
            children: [
              const LoginBrandHeader(),
              FormErrorBanner(message: state.formError),
              LoginCredentialsFields(
                emailController: _email,
                passwordController: _password,
                errors: state.fieldErrors,
                onSubmitted: _submit,
              ),
              LoginOptionsRow(
                rememberMe: state.rememberMe,
                onRememberMeChanged: controller.setRememberMe,
                onForgotPassword: () => context.push(AppRoutes.forgotPasswordFor(_email.text)),
              ),
              AppButton(label: 'Se connecter', loading: state.isSubmitting, onPressed: _submit),
              if (AppConfig.hasDemoAccount) DemoAccountBox(onFill: _fillDemoAccount),
              RegisterPrompt(onTap: () => context.push(AppRoutes.register)),
              if (!AppConfig.isProduction) const ApiEnvironmentLabel(),
            ],
          ),
        ),
      ),
    );
  }
}
