import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/domain/entities/post_visibility.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/official_badge.dart';
import 'package:flutter/material.dart';

/// Auteur, date, communauté, visibilité et menu d'une publication.
class PostCardHeader extends StatelessWidget {
  const PostCardHeader({
    super.key,
    required this.post,
    required this.author,
    required this.onMenuTap,
    required this.onAuthorTap,
    this.communityName,
    this.onCommunityTap,
  });

  final Post post;
  final User? author;
  final VoidCallback onMenuTap;
  final VoidCallback onAuthorTap;
  final String? communityName;
  final VoidCallback? onCommunityTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final author = this.author;
    final secondary = colors.textSecondary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 0),
      child: Row(
        children: [
          AppAvatar(
            initials: author?.initials ?? '…',
            color: author == null ? colors.border : ColorParser.fromHex(author.avatarColor),
            imagePath: author?.avatarImage,
            onTap: author == null ? null : onAuthorTap,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: GestureDetector(
                        onTap: author == null ? null : onAuthorTap,
                        child: Text(
                          author?.displayName ?? 'Membre',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text),
                        ),
                      ),
                    ),
                    if (author?.isOfficial ?? false) ...[
                      const SizedBox(width: 4),
                      const OfficialBadge(),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    MutedText(DateFormatter.relative(post.createdAt)),
                    if (post.editedAt != null) const MutedText(' · modifié'),
                    if (post.pinnedAt != null) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.push_pin, size: 14, color: colors.primary),
                    ],
                    if (communityName != null) ...[
                      const MutedText(' · '),
                      Flexible(
                        child: GestureDetector(
                          onTap: onCommunityTap,
                          child: Text(
                            communityName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(color: colors.primary),
                          ),
                        ),
                      ),
                    ],
                    if (post.visibility == PostVisibility.communityMembers) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.groups, size: 14, color: secondary),
                    ],
                    if (post.visibility == PostVisibility.onlyMe) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.lock_outline, size: 14, color: secondary),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Options de la publication',
            onPressed: onMenuTap,
            icon: Icon(Icons.more_horiz, color: secondary),
          ),
        ],
      ),
    );
  }
}
