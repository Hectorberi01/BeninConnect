import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// Boutons « Précédent » et « Suivant » / « Commencer ».
class OnboardingNavigationBar extends StatelessWidget {
  const OnboardingNavigationBar({
    super.key,
    required this.canGoBack,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
  });

  final bool canGoBack;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          if (canGoBack) ...[
            Expanded(
              child: AppButton(label: 'Précédent', kind: AppButtonKind.outline, onPressed: onPrevious),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: AppButton(label: isLast ? 'Commencer' : 'Suivant', onPressed: onNext),
          ),
        ],
      ),
    );
  }
}
