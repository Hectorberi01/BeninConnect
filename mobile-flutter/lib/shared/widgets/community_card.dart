import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/membership_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Carte pleine largeur d'une communauté.
class CommunityCard extends StatelessWidget {
  const CommunityCard({
    super.key,
    required this.community,
    required this.status,
    required this.busy,
    required this.onTap,
    required this.onMembershipPressed,
  });

  final Community community;
  final MembershipStatus status;
  final bool busy;
  final VoidCallback onTap;
  final VoidCallback onMembershipPressed;

  String get _members => community.memberCount == 0
      ? 'Aucun membre'
      : DateFormatter.plural(community.memberCount, 'membre');

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 110, width: double.infinity, child: AppImage(path: community.coverImage)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        community.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h3.copyWith(color: colors.text),
                      ),
                    ),
                    if (community.isPrivate) Icon(Icons.lock_outline, size: 18, color: colors.textSecondary),
                  ],
                ),
                const SizedBox(height: 6),
                MutedText(community.description, maxLines: 2),
                const SizedBox(height: 10),
                Row(
                  children: [
                    AppTag(label: community.category),
                    const SizedBox(width: 8),
                    Expanded(child: MutedText('${community.location} · $_members', maxLines: 1)),
                  ],
                ),
                const SizedBox(height: 12),
                MembershipButton(
                  status: status,
                  isPrivate: community.isPrivate,
                  busy: busy,
                  small: true,
                  onPressed: onMembershipPressed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
