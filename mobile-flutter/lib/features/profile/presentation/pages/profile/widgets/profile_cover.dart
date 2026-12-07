import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/cover_edit_button.dart';
import 'package:beninconnect/shared/widgets/cover_round_button.dart';
import 'package:flutter/material.dart';

/// Couverture du profil : retour, réglages ou options, bouton « Couverture » pour soi.
class ProfileCover extends StatelessWidget {
  const ProfileCover({
    super.key,
    required this.coverImage,
    required this.height,
    required this.onCoverTap,
    this.onBack,
    this.onSettings,
    this.onOptions,
    this.onEditCover,
    this.isUploading = false,
  });

  final String? coverImage;
  final double height;
  final VoidCallback onCoverTap;
  final VoidCallback? onBack;
  final VoidCallback? onSettings;
  final VoidCallback? onOptions;
  final VoidCallback? onEditCover;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(onTap: coverImage == null ? null : onCoverTap, child: AppImage(path: coverImage)),
          Positioned(
            top: top + 4,
            left: 8,
            right: 8,
            child: Row(
              children: [
                if (onBack case final onBack?)
                  CoverRoundButton(icon: Icons.arrow_back, tooltip: 'Retour', onPressed: onBack),
                const Spacer(),
                if (onSettings case final onSettings?)
                  CoverRoundButton(icon: Icons.settings_outlined, tooltip: 'Paramètres', onPressed: onSettings),
                if (onOptions case final onOptions?)
                  CoverRoundButton(icon: Icons.more_horiz, tooltip: 'Options du membre', onPressed: onOptions),
              ],
            ),
          ),
          if (onEditCover case final onEditCover?)
            Positioned(
              right: 12,
              bottom: 12,
              child: CoverEditButton(onPressed: onEditCover, isUploading: isUploading),
            ),
        ],
      ),
    );
  }
}
