import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/membership_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Catégorie, nom, lieu, membres, date de création, description et adhésion.
class CommunityInfoSection extends StatelessWidget {
  const CommunityInfoSection({
    super.key,
    required this.community,
    required this.status,
    required this.busy,
    required this.onMembershipPressed,
  });

  final Community community;
  final MembershipStatus status;
  final bool busy;
  final VoidCallback onMembershipPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppTag(label: community.category),
              const SizedBox(width: 8),
              AppTag(label: community.isPrivate ? 'Privée' : 'Publique', tone: AppTagTone.neutral),
            ],
          ),
          const SizedBox(height: 10),
          Text(community.name, style: AppTextStyles.h1.copyWith(color: colors.text)),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              Icon(Icons.place_outlined, size: 16, color: colors.textSecondary),
              MutedText(community.location),
              const MutedText('·'),
              Icon(Icons.people_outline, size: 16, color: colors.textSecondary),
              MutedText(DateFormatter.plural(community.memberCount, 'membre')),
            ],
          ),
          const SizedBox(height: 4),
          MutedText('Créée le ${DateFormatter.longDate(community.createdAt)}'),
          const SizedBox(height: 12),
          Text(community.description, style: AppTextStyles.body.copyWith(color: colors.text)),
          const SizedBox(height: 16),
          MembershipButton(
            status: status,
            isPrivate: community.isPrivate,
            busy: busy,
            onPressed: onMembershipPressed,
          ),
        ],
      ),
    );
  }
}
