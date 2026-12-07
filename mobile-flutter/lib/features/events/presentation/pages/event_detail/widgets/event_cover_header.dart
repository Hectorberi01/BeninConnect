import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/cover_round_button.dart';
import 'package:flutter/material.dart';

/// Image de l'événement, retour et partage.
class EventCoverHeader extends StatelessWidget {
  const EventCoverHeader({super.key, required this.imagePath, required this.onBack, required this.onShare});

  final String? imagePath;
  final VoidCallback onBack;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: 220 + top,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppImage(path: imagePath),
          Positioned(
            top: top + 4,
            left: 8,
            child: CoverRoundButton(icon: Icons.arrow_back, tooltip: 'Retour', onPressed: onBack),
          ),
          Positioned(
            top: top + 4,
            right: 8,
            child: CoverRoundButton(icon: Icons.share_outlined, tooltip: "Partager l'événement", onPressed: onShare),
          ),
        ],
      ),
    );
  }
}
