import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/official_badge.dart';
import 'package:flutter/material.dart';

/// En-tête : retour, membre (présence, saisie) et menu.
class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.other,
    required this.status,
    required this.statusHighlighted,
    required this.online,
    required this.onBack,
    required this.onProfile,
    required this.onMenu,
  });

  final User other;
  final String status;
  final bool statusHighlighted;
  final bool online;
  final VoidCallback onBack;
  final VoidCallback? onProfile;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(4, MediaQuery.paddingOf(context).top + 4, 4, 8),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          IconButton(tooltip: 'Retour', icon: const Icon(Icons.arrow_back), onPressed: onBack),
          Expanded(
            child: Semantics(
              button: onProfile != null,
              label: 'Profil de ${other.displayName}',
              child: GestureDetector(
                onTap: onProfile,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Stack(
                      children: [
                        AppAvatar(
                          initials: other.initials,
                          color: ColorParser.fromHex(other.avatarColor),
                          imagePath: other.avatarImage,
                          size: 38,
                        ),
                        if (online)
                          Positioned(
                            right: -1,
                            bottom: -1,
                            child: Container(
                              width: 13,
                              height: 13,
                              decoration: BoxDecoration(
                                color: colors.success,
                                shape: BoxShape.circle,
                                border: Border.all(color: colors.surface, width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  other.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text),
                                ),
                              ),
                              if (other.isOfficial) ...[const SizedBox(width: 4), const OfficialBadge()],
                            ],
                          ),
                          if (status.isNotEmpty)
                            Text(
                              status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: statusHighlighted ? colors.primary : colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(tooltip: 'Options de la discussion', icon: const Icon(Icons.more_vert), onPressed: onMenu),
        ],
      ),
    );
  }
}
