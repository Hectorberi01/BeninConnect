import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/feed/presentation/pages/home/widgets/home_round_button.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// En-tête de l'accueil : avatar, salutation, recherche et notifications.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.user,
    required this.onProfileTap,
    required this.onSearchTap,
    required this.onNotificationsTap,
    this.unreadNotifications = 0,
  });

  final User user;
  final VoidCallback onProfileTap;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationsTap;
  final int unreadNotifications;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 16, 8),
      child: Row(
        children: [
          Stack(
            children: [
              AppAvatar(
                initials: user.initials,
                color: ColorParser.fromHex(user.avatarColor),
                imagePath: user.avatarImage,
                size: 48,
                onTap: onProfileTap,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: colors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.background, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bonjour ${user.firstName} 👋',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.h3.copyWith(color: colors.text),
                ),
                const MutedText('Bienvenue sur BéninConnect', maxLines: 1),
              ],
            ),
          ),
          HomeRoundButton(icon: Icons.search, label: 'Rechercher', onTap: onSearchTap),
          const SizedBox(width: 10),
          HomeRoundButton(
            icon: Icons.notifications_none,
            label: 'Notifications',
            badge: unreadNotifications,
            onTap: onNotificationsTap,
          ),
        ],
      ),
    );
  }
}
