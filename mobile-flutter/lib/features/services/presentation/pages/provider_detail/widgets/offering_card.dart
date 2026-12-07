import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/rules/service_price.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/services/presentation/pages/provider_detail/widgets/offering_photos.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Offre de la fiche : titre, prix, description, photos ; devis et signalement si ce n'est pas la mienne.
class OfferingCard extends StatelessWidget {
  const OfferingCard({super.key, required this.offering, this.onQuote, this.onReport});

  final ServiceOffering offering;
  final VoidCallback? onQuote;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final o = offering;
    final duration = o.durationMinutes == null ? '' : ' · ${ServiceTexts.duration(o.durationMinutes!)}';
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.title, style: AppTextStyles.label.copyWith(fontSize: 16, color: colors.text)),
                    MutedText('${o.categoryName}$duration'),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                ServicePrice.of(o.priceType, o.priceAmount, o.currency),
                style: AppTextStyles.label.copyWith(color: colors.primary),
              ),
            ],
          ),
          if (o.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(o.description, style: AppTextStyles.body.copyWith(color: colors.text)),
          ],
          if (o.images.isNotEmpty) ...[const SizedBox(height: 10), OfferingPhotos(paths: o.images)],
          if (onQuote != null || onReport != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                if (onQuote != null)
                  Expanded(
                    child: AppButton(
                      label: 'Demander un devis',
                      icon: Icons.outgoing_mail,
                      small: true,
                      onPressed: onQuote,
                    ),
                  ),
                if (onReport != null)
                  IconButton(tooltip: 'Signaler cette offre', icon: const Icon(Icons.flag_outlined), onPressed: onReport),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
