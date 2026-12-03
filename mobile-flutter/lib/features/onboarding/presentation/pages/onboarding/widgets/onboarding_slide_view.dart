import 'dart:math' as math;

import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/onboarding/domain/entities/onboarding_slide.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Illustration, titre et texte d'une étape.
class OnboardingSlideView extends StatelessWidget {
  const OnboardingSlideView({super.key, required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    // Réduite sur les petits écrans pour garder texte et boutons visibles.
    final size = math.min(math.min(screen.width - 56, 360.0), screen.height * 0.4);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: AppImage(path: slide.imagePath, width: size, height: size, semanticLabel: slide.title),
          ),
          const SizedBox(height: 24),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(color: context.colors.text),
          ),
          const SizedBox(height: 12),
          MutedText(slide.description, textAlign: TextAlign.center, style: AppTextStyles.body),
        ],
      ),
    );
  }
}
