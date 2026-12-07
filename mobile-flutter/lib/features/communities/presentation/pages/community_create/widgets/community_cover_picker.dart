import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Aperçu 16:9 de la couverture et bouton « Importer une photo ».
class CommunityCoverPicker extends StatelessWidget {
  const CommunityCoverPicker({super.key, required this.cover, required this.isUploading, required this.onImport});

  final String? cover;
  final bool isUploading;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Image de couverture', style: AppTextStyles.label.copyWith(color: context.colors.text)),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: 'Importer une photo de couverture',
          child: GestureDetector(
            onTap: isUploading ? null : onImport,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: Color(0xFF1F2937)),
                    if (cover != null) AppImage(path: cover),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(color: const Color(0x8C000000), borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isUploading)
                              const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            else
                              const Icon(Icons.add_photo_alternate_outlined, size: 18, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              isUploading ? 'Envoi…' : 'Importer une photo',
                              style: AppTextStyles.label.copyWith(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
