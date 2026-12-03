import 'package:beninconnect/features/communities/presentation/pages/community_detail/widgets/cover_round_button.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Photo de couverture avec retour, partage et signalement.
class CommunityCoverHeader extends StatelessWidget {
  const CommunityCoverHeader({
    super.key,
    required this.coverImage,
    required this.onBack,
    required this.onShare,
    this.onReport,
  });

  final String? coverImage;
  final VoidCallback onBack;
  final VoidCallback onShare;

  /// Absent pour le créateur.
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 190 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(path: coverImage),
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
                CoverRoundButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Partager la communauté',
                  onPressed: onShare,
                ),
                if (onReport != null) ...[
                  const SizedBox(width: 8),
                  CoverRoundButton(
                    icon: Icons.flag_outlined,
                    tooltip: 'Signaler la communauté',
                    onPressed: onReport!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
