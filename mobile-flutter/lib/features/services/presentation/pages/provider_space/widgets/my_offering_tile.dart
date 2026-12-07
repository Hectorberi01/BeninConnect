import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/entities/service_hidden_reason.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/rules/service_price.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Une de mes offres : catégorie, prix, photos, état ; appui pour modifier.
class MyOfferingTile extends StatelessWidget {
  const MyOfferingTile({super.key, required this.offering, required this.onTap, required this.onDelete});

  final ServiceOffering offering;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final o = offering;
    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(o.title, style: AppTextStyles.label.copyWith(fontSize: 15, color: context.colors.text)),
                MutedText(
                  '${o.categoryName} · ${ServicePrice.of(o.priceType, o.priceAmount, o.currency)} · '
                  '${o.images.length} photo(s)',
                ),
              ],
            ),
          ),
          if (!o.isActive) const AppTag(label: 'Désactivée', tone: AppTagTone.neutral),
          if (o.hiddenReason != ServiceHiddenReason.none) ...[
            const SizedBox(width: 4),
            const AppTag(label: 'En vérification', tone: AppTagTone.warning),
          ],
          IconButton(tooltip: 'Supprimer l’offre', icon: const Icon(Icons.delete_outline), onPressed: onDelete),
        ],
      ),
    );
  }
}
