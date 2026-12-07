import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/services/domain/rules/offering_form_rules.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Photos de l'offre : vignettes retirables, envois en cours, bouton d'ajout.
class OfferingPhotosGrid extends StatelessWidget {
  const OfferingPhotosGrid({
    super.key,
    required this.images,
    required this.uploading,
    required this.preparing,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> images;
  final int uploading;
  final bool preparing;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;

  static const _size = 96.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget placeholder(String label) => Container(
          width: _size,
          height: _size,
          decoration: BoxDecoration(color: colors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(height: 6),
              MutedText(label),
            ],
          ),
        );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final path in images)
          SizedBox(
            width: _size,
            height: _size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(12), child: AppImage(path: path)),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Semantics(
                    button: true,
                    label: 'Retirer la photo',
                    child: GestureDetector(
                      onTap: () => onRemove(path),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        for (var i = 0; i < uploading; i++) placeholder('Envoi…'),
        if (preparing) placeholder('Préparation…'),
        if (!preparing && images.length + uploading < OfferingFormRules.maxImages)
          Semantics(
            button: true,
            label: 'Ajouter des photos',
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: _size,
                height: _size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, color: colors.primary),
                    const SizedBox(height: 4),
                    const MutedText('Ajouter'),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
