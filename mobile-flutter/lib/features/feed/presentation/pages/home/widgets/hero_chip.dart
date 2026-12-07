import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/shared/widgets/pressable_scale.dart';
import 'package:flutter/material.dart';

/// Bouton blanc d'une bannière : icône verte et libellé.
class HeroChip extends StatelessWidget {
  const HeroChip({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: const Color(0xFF087F5B)),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: AppTextStyles.label.copyWith(fontSize: 10.5, color: const Color(0xFF111827)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
