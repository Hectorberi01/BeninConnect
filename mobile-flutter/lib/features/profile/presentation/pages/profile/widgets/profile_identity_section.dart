import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_meta_line.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/official_badge.dart';
import 'package:flutter/material.dart';

/// Nom, badge officiel, profession, villes et ancienneté.
class ProfileIdentitySection extends StatelessWidget {
  const ProfileIdentitySection({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Row(
          children: [
            Flexible(child: Text(user.displayName, style: AppTextStyles.h2.copyWith(color: colors.text))),
            if (user.isOfficial) ...[const SizedBox(width: 6), const OfficialBadge()],
          ],
        ),
        if (user.isOfficial)
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: MutedText("Compte officiel · publications vérifiées par l'équipe BéninConnect"),
          ),
        if (user.profession.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(user.profession, style: AppTextStyles.body.copyWith(color: colors.text)),
          ),
        if (user.location.isNotEmpty) ProfileMetaLine(icon: Icons.place_outlined, text: user.location),
        if (user.originCity.isNotEmpty)
          ProfileMetaLine(icon: Icons.home_outlined, text: 'Originaire de ${user.originCity}'),
        ProfileMetaLine(
          icon: Icons.calendar_today_outlined,
          text: 'Membre depuis ${DateFormatter.monthYear(user.joinedAt)}',
        ),
      ],
    );
  }
}
