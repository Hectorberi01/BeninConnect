import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:flutter/material.dart';

/// Communauté privée vue par un non-membre.
class CommunityRestrictedView extends StatelessWidget {
  const CommunityRestrictedView({super.key, required this.requestPending});

  final bool requestPending;

  @override
  Widget build(BuildContext context) {
    return EmptyStateView(
      icon: Icons.lock_outline,
      title: 'Communauté privée',
      message: requestPending
          ? 'Votre demande est en attente de validation par les administrateurs.'
          : 'Rejoignez cette communauté pour voir ses publications et ses membres.',
    );
  }
}
