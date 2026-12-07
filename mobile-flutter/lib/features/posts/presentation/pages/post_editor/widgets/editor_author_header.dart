import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Auteur et visibilité choisie.
class EditorAuthorHeader extends StatelessWidget {
  const EditorAuthorHeader({super.key, required this.me, required this.visibilityLabel});

  final User me;
  final String visibilityLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          AppAvatar(initials: me.initials, color: ColorParser.fromHex(me.avatarColor), imagePath: me.avatarImage),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(me.displayName, style: AppTextStyles.label.copyWith(fontSize: 15, color: context.colors.text)),
              MutedText(visibilityLabel),
            ],
          ),
        ],
      ),
    );
  }
}
