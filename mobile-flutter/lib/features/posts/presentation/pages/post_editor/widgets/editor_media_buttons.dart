import 'package:beninconnect/features/media/domain/entities/video_rules.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Boutons « Photos » et « Vidéo », limite de durée.
class EditorMediaButtons extends StatelessWidget {
  const EditorMediaButtons({
    super.key,
    required this.hasPhotos,
    required this.hasVideo,
    required this.canAddPhotos,
    required this.isPreparingVideo,
    required this.onAddPhotos,
    required this.onChooseVideo,
  });

  final bool hasPhotos;
  final bool hasVideo;
  final bool canAddPhotos;
  final bool isPreparingVideo;
  final VoidCallback onAddPhotos;
  final VoidCallback onChooseVideo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: hasPhotos ? 'Ajouter des photos' : 'Photos',
                icon: Icons.add_photo_alternate_outlined,
                kind: AppButtonKind.outline,
                onPressed: canAddPhotos && !isPreparingVideo ? onAddPhotos : null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: hasVideo ? 'Changer la vidéo' : 'Vidéo',
                icon: Icons.video_call_outlined,
                kind: AppButtonKind.outline,
                loading: isPreparingVideo,
                onPressed: onChooseVideo,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        MutedText(
          isPreparingVideo
              ? 'Préparation de la vidéo…'
              : 'Vidéo : ${VideoRules.maxSeconds} secondes au plus.',
        ),
      ],
    );
  }
}
