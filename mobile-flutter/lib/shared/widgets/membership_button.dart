import 'package:beninconnect/features/communities/domain/entities/membership_status.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// Bouton d'adhésion : Rejoindre / Demander / Demande envoyée / Membre / Créateur.
class MembershipButton extends StatelessWidget {
  const MembershipButton({
    super.key,
    required this.status,
    required this.isPrivate,
    required this.onPressed,
    this.busy = false,
    this.small = false,
  });

  final MembershipStatus status;
  final bool isPrivate;
  final VoidCallback onPressed;
  final bool busy;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      MembershipStatus.owner => AppButton(
          label: 'Créateur',
          icon: Icons.workspace_premium_outlined,
          kind: AppButtonKind.secondary,
          small: small,
        ),
      MembershipStatus.member => AppButton(
          label: 'Membre',
          icon: Icons.check,
          kind: AppButtonKind.secondary,
          small: small,
          loading: busy,
          onPressed: onPressed,
        ),
      MembershipStatus.pending => AppButton(
          label: 'Demande envoyée',
          icon: Icons.schedule,
          kind: AppButtonKind.outline,
          small: small,
          loading: busy,
          onPressed: onPressed,
        ),
      MembershipStatus.none => AppButton(
          label: isPrivate ? 'Demander' : 'Rejoindre',
          icon: isPrivate ? Icons.lock_outline : Icons.add,
          small: small,
          loading: busy,
          onPressed: onPressed,
        ),
    };
  }
}
