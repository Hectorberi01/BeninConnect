import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Avatar avec pastille appareil photo et consigne.
class ProfileEditAvatar extends StatelessWidget {
  const ProfileEditAvatar({
    super.key,
    required this.initials,
    required this.color,
    required this.image,
    required this.isUploading,
    required this.onTap,
  });

  final String initials;
  final String color;
  final String? image;
  final bool isUploading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
        children: [
          Semantics(
            button: true,
            label: 'Changer la photo de profil',
            child: GestureDetector(
              onTap: isUploading ? null : onTap,
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: AppAvatar(initials: initials, color: ColorParser.fromHex(color), imagePath: image, size: 92),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 2,
                    child: Container(
                      width: 32,
                      height: 32,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.surface, width: 2),
                      ),
                      child: isUploading
                          ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                          : const Icon(Icons.photo_camera, size: 15, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          MutedText(image == null ? 'Ajoutez une photo (sinon vos initiales)' : 'Touchez la photo pour la changer'),
        ],
    );
  }
}
