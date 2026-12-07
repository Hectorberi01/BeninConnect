import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/services/domain/entities/document_status.dart';
import 'package:beninconnect/features/services/domain/entities/provider_document.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Justificatif envoyé : type, fichier, état ; retirable tant qu'il n'est pas validé.
class ProviderDocumentRow extends StatelessWidget {
  const ProviderDocumentRow({super.key, required this.document, required this.onRemove});

  final ProviderDocument document;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final d = document;
    final note = d.reviewNote == null ? '' : ' · ${d.reviewNote}';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border, width: 0.5))),
      child: Row(
        children: [
          Icon(Icons.description_outlined, color: colors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.kind.label, maxLines: 1, style: AppTextStyles.body.copyWith(color: colors.text)),
                MutedText('${d.originalName} · ${DateFormatter.relative(d.uploadedAt)}$note', maxLines: 1),
              ],
            ),
          ),
          AppTag(
            label: d.status.label,
            tone: switch (d.status) {
              DocumentStatus.approved => AppTagTone.primary,
              DocumentStatus.pending => AppTagTone.warning,
              DocumentStatus.rejected => AppTagTone.neutral,
            },
          ),
          if (d.status != DocumentStatus.approved)
            IconButton(tooltip: 'Retirer', iconSize: 18, icon: const Icon(Icons.close), onPressed: onRemove),
        ],
      ),
    );
  }
}
