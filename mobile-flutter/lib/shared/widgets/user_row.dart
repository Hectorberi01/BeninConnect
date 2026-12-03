import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Ligne d'un membre : avatar, nom, sous-titre et badge facultatif.
class UserRow extends StatelessWidget {
  const UserRow({
    super.key,
    required this.user,
    required this.onTap,
    this.subtitle,
    this.badge,
  });

  final User user;
  final VoidCallback onTap;
  final String? subtitle;
  final String? badge;

  String get _subtitle =>
      subtitle ?? [user.profession, user.city].where((s) => s.isNotEmpty).join(' · ');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border))),
        child: Row(
          children: [
            AppAvatar(
              initials: user.initials,
              color: ColorParser.fromHex(user.avatarColor),
              imagePath: user.avatarImage,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text),
                  ),
                  if (_subtitle.isNotEmpty) MutedText(_subtitle, maxLines: 1),
                ],
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 8),
              AppTag(label: badge!),
            ],
            Icon(Icons.chevron_right, color: colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
