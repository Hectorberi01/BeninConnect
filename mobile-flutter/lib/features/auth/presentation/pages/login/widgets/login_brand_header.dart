import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/brand_logo.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Logo et message d'accueil de la connexion.
class LoginBrandHeader extends StatelessWidget {
  const LoginBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 28),
      child: Column(
        children: [
          BrandLogo(background: colors.primary, foreground: Colors.white),
          const SizedBox(height: 16),
          Text('Bon retour !', style: AppTextStyles.h1.copyWith(color: colors.text)),
          const SizedBox(height: 6),
          const MutedText('Connectez-vous à BéninConnect', style: AppTextStyles.body),
        ],
      ),
    );
  }
}
