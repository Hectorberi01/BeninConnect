import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Avatar, nom, email et ville du membre connecté.
class ProfileIdentityCard extends StatelessWidget {
  const ProfileIdentityCard({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          AppAvatar(
            initials: user.initials,
            color: ColorParser.fromHex(user.avatarColor),
            imagePath: user.avatarImage,
            size: 88,
          ),
          const SizedBox(height: 14),
          Text(user.displayName, style: AppTextStyles.h2.copyWith(color: context.colors.text)),
          const SizedBox(height: 4),
          MutedText(user.email),
          if (user.location.isNotEmpty) ...[
            const SizedBox(height: 2),
            MutedText(user.location),
          ],
        ],
      ),
    );
  }
}
