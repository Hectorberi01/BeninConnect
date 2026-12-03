import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:flutter/material.dart';

/// Écran pas encore porté depuis l'application Expo.
class MigrationPlaceholder extends StatelessWidget {
  const MigrationPlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: EmptyStateView(
        icon: Icons.construction,
        title: title,
        message: 'Cet écran est en cours de migration vers Flutter.',
      ),
    );
  }
}
