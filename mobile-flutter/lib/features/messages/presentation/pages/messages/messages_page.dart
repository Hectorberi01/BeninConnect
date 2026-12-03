import 'package:beninconnect/shared/widgets/migration_placeholder.dart';
import 'package:beninconnect/shared/widgets/screen_background.dart';
import 'package:flutter/material.dart';

/// Messages (à porter depuis mobile-expo, voir docs/MIGRATION.md).
class MessagesPage extends StatelessWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: ScreenBackground(
        child: SafeArea(child: MigrationPlaceholder(title: 'Messages')),
      ),
    );
  }
}
