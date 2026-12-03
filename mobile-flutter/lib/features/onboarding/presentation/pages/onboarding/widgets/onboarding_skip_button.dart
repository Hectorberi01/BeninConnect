import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// « Passer » en haut à droite (masqué à la dernière étape).
class OnboardingSkipButton extends StatelessWidget {
  const OnboardingSkipButton({super.key, required this.visible, required this.onSkip});

  final bool visible;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Align(
        alignment: Alignment.centerRight,
        child: visible
            ? AppButton(label: 'Passer', kind: AppButtonKind.ghost, small: true, onPressed: onSkip)
            : null,
      ),
    );
  }
}
