import 'package:beninconnect/features/auth/presentation/pages/forgot_password/logic/forgot_password_field.dart';
import 'package:beninconnect/shared/widgets/form_intro_header.dart';
import 'package:flutter/material.dart';

/// Explication adaptée à l'étape en cours.
class ForgotPasswordIntro extends StatelessWidget {
  const ForgotPasswordIntro({super.key, required this.step, required this.email});

  final ForgotPasswordStep step;
  final String email;

  @override
  Widget build(BuildContext context) {
    return switch (step) {
      ForgotPasswordStep.email => const FormIntroHeader(
          icon: Icons.lock_reset,
          title: 'Réinitialiser le mot de passe',
          message:
              'Saisissez votre adresse email : nous vous enverrons un code pour choisir un nouveau mot de passe.',
        ),
      ForgotPasswordStep.code => FormIntroHeader(
          icon: Icons.forward_to_inbox,
          title: 'Choisissez un nouveau mot de passe',
          message:
              "Si un compte existe pour $email, un code à 6 chiffres vient d'y être envoyé. Saisissez-le ci-dessous.",
        ),
    };
  }
}
