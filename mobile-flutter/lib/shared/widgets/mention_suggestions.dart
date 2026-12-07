import 'package:beninconnect/core/theme/app_radius.dart';
import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/features/users/presentation/controllers/user_search_provider.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Membres proposés pendant la saisie d'une @mention.
class MentionSuggestions extends ConsumerWidget {
  const MentionSuggestions({super.key, required this.query, required this.onPicked});

  static const maxResults = 5;

  final String query;
  final ValueChanged<User> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(userSearchProvider(query)).value ?? const [];
    if (users.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      decoration: BoxDecoration(
        color: colors.glassStrong,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.glassBorder),
        boxShadow: AppShadows.depth(colors, 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final user in users.take(maxResults))
            InkWell(
              onTap: () => onPicked(user),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    AppAvatar(
                      initials: user.initials,
                      color: ColorParser.fromHex(user.avatarColor),
                      imagePath: user.avatarImage,
                      size: 30,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        user.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(fontSize: 14, color: colors.text),
                      ),
                    ),
                    if (user.city.isNotEmpty) MutedText(user.city, maxLines: 1),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
