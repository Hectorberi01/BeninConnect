import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/shared/widgets/benin_flag_stripe.dart';
import 'package:beninconnect/shared/widgets/brand_logo.dart';
import 'package:flutter/material.dart';

/// Logo, nom et slogan de l'écran de démarrage.
class SplashBrand extends StatelessWidget {
  const SplashBrand({super.key});

  static const _green = Color(0xFF087F5B);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogo(size: 88, background: Colors.white, foreground: _green),
        const SizedBox(height: 20),
        Text('BéninConnect', style: AppTextStyles.h1.copyWith(fontSize: 30, color: Colors.white)),
        const SizedBox(height: 8),
        Text(
          'La communauté béninoise, partout dans le monde',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: const Color(0xFFD1FAE5)),
        ),
        const SizedBox(height: 24),
        const BeninFlagStripe(),
      ],
    );
  }
}
