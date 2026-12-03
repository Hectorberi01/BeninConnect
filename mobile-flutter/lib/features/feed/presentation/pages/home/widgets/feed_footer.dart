import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Bas du fil : chargement de la page suivante ou « Vous êtes à jour ».
class FeedFooter extends StatelessWidget {
  const FeedFooter({super.key, required this.hasMore, required this.isLoadingMore});

  final bool hasMore;
  final bool isLoadingMore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: hasMore
            ? (isLoadingMore
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const SizedBox(height: 24))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_outline, color: context.colors.primary),
                  const SizedBox(width: 8),
                  const MutedText('Vous êtes à jour'),
                ],
              ),
      ),
    );
  }
}
