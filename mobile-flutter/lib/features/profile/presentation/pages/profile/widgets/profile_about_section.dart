import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Biographie et centres d'intérêt.
class ProfileAboutSection extends StatelessWidget {
  const ProfileAboutSection({super.key, required this.user, required this.isMe});

  final User user;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final bio = user.bio.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bio.isNotEmpty)
            Text(bio, style: AppTextStyles.body.copyWith(color: context.colors.text))
          else
            MutedText(
              isMe ? 'Ajoutez une biographie pour vous présenter à la communauté.' : 'Pas encore de biographie.',
            ),
          if (user.interests.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final interest in user.interests) AppTag(label: interest)],
            ),
          ],
        ],
      ),
    );
  }
}
