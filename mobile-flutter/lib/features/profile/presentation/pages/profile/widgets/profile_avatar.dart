import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:flutter/material.dart';

/// Grand avatar cerclé ; pastille appareil photo quand il est modifiable.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.user,
    required this.onTap,
    this.editable = false,
    this.isUploading = false,
  });

  /// Diamètre de l'avatar (anneau compris : + 8).
  static const size = 92.0;

  final User user;
  final VoidCallback? onTap;
  final bool editable;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: onTap != null,
      label: editable ? 'Changer la photo de profil' : 'Photo de profil',
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colors.glassStrong,
              shape: BoxShape.circle,
              border: Border.all(color: colors.glassBorder),
            ),
            child: AppAvatar(
              initials: user.initials,
              color: ColorParser.fromHex(user.avatarColor),
              imagePath: user.avatarImage,
              size: size,
              onTap: isUploading ? null : onTap,
            ),
          ),
          if (editable)
            Positioned(
              right: 2,
              bottom: 4,
              child: IgnorePointer(
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: isUploading
                      ? const CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                      : const Icon(Icons.photo_camera, size: 14, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
