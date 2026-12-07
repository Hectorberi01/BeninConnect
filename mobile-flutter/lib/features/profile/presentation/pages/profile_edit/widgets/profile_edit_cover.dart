import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/cover_edit_button.dart';
import 'package:flutter/material.dart';

/// Aperçu arrondi de la couverture avec le bouton « Couverture ».
class ProfileEditCover extends StatelessWidget {
  const ProfileEditCover({super.key, required this.cover, required this.onEdit, required this.isUploading});

  final String? cover;
  final VoidCallback onEdit;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: 140,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(path: cover),
            Positioned(top: 10, right: 10, child: CoverEditButton(onPressed: onEdit, isUploading: isUploading)),
          ],
        ),
      ),
    );
  }
}
