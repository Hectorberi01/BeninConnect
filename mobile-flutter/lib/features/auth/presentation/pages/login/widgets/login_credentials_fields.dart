import 'package:beninconnect/features/auth/presentation/pages/login/logic/login_form_validator.dart';
import 'package:beninconnect/shared/widgets/app_password_field.dart';
import 'package:beninconnect/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';

/// Champs email et mot de passe.
class LoginCredentialsFields extends StatelessWidget {
  const LoginCredentialsFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.errors,
    required this.onSubmitted,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final LoginFieldErrors errors;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          controller: emailController,
          label: 'Adresse email',
          placeholder: 'vous@exemple.com',
          icon: Icons.email_outlined,
          error: errors.email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
        ),
        AppPasswordField(
          controller: passwordController,
          label: 'Mot de passe',
          placeholder: 'Votre mot de passe',
          error: errors.password,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmitted(),
        ),
      ],
    );
  }
}
