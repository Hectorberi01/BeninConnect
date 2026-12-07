import 'package:beninconnect/shared/widgets/cover_round_button.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/cover_edit_button.dart';
import 'package:flutter/material.dart';

/// Photo de couverture avec retour, partage, signalement et changement de couverture.
class CommunityCoverHeader extends StatelessWidget {
  const CommunityCoverHeader({
    super.key,
    required this.coverImage,
    required this.onBack,
    required this.onShare,
    required this.onCoverTap,
    this.onReport,
    this.onEditCover,
    this.isUploadingCover = false,
  });

  final String? coverImage;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onCoverTap;

  /// Absent pour le créateur.
  final VoidCallback? onReport;

  /// Créateur et modérateurs seulement.
  final VoidCallback? onEditCover;
  final bool isUploadingCover;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 190 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(onTap: coverImage == null ? null : onCoverTap, child: AppImage(path: coverImage)),
          Positioned(
            top: top + 4,
            left: 8,
            child: CoverRoundButton(icon: Icons.arrow_back, tooltip: 'Retour', onPressed: onBack),
          ),
          Positioned(
            top: top + 4,
            right: 8,
            child: Row(
              children: [
                CoverRoundButton(icon: Icons.share_outlined, tooltip: 'Partager la communauté', onPressed: onShare),
                if (onReport != null) ...[
                  const SizedBox(width: 8),
                  CoverRoundButton(icon: Icons.flag_outlined, tooltip: 'Signaler la communauté', onPressed: onReport!),
                ],
              ],
            ),
          ),
          if (onEditCover != null)
            Positioned(
              right: 12,
              bottom: 12,
              child: CoverEditButton(onPressed: onEditCover!, isUploading: isUploadingCover),
            ),
        ],
      ),
    );
  }
}
