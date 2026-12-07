import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Bandeau « Proposer un service » ou « Mon espace prestataire ».
class OfferBanner extends StatelessWidget {
  const OfferBanner({super.key, required this.hasProfile, required this.onTap});

  final bool hasProfile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Material(
        color: colors.primary,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), shape: BoxShape.circle),
                  child: Icon(hasProfile ? Icons.badge_outlined : Icons.add_business_outlined, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasProfile ? 'Mon espace prestataire' : 'Proposer un service',
                        style: AppTextStyles.label.copyWith(fontSize: 16, color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hasProfile
                            ? 'Ajouter une offre, voir les demandes reçues.'
                            : 'Coiffure, cours, traiteur… Faites-vous connaître de la communauté.',
                        style: AppTextStyles.caption.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                Icon(hasProfile ? Icons.chevron_right : Icons.add, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
