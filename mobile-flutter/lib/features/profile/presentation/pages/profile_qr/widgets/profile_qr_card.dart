import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Carte du membre avec le code QR de son profil.
class ProfileQrCard extends StatelessWidget {
  const ProfileQrCard({super.key, required this.user, required this.link});

  final User user;
  final String link;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.glassStrong,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.glassBorder),
        boxShadow: AppShadows.depth(colors, 3),
      ),
      child: Column(
        children: [
          AppAvatar(
            initials: user.initials,
            color: ColorParser.fromHex(user.avatarColor),
            imagePath: user.avatarImage,
            size: 64,
          ),
          const SizedBox(height: 10),
          Text(user.displayName, style: AppTextStyles.h3.copyWith(color: colors.text), textAlign: TextAlign.center),
          if (user.location.isNotEmpty) MutedText(user.location),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 16),
            padding: const EdgeInsets.all(14),
            // Fond blanc même en mode sombre : lisible par les appareils photo.
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Semantics(
              label: 'Code QR du profil de ${user.displayName}',
              child: QrImageView(data: link, size: 240, padding: EdgeInsets.zero),
            ),
          ),
          const MutedText(
            "Scannez ce code avec l'appareil photo pour ouvrir le profil sur BéninConnect.",
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
