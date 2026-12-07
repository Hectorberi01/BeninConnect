import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Titre « Commentaires » et nombre.
class CommentsHeader extends StatelessWidget {
  const CommentsHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border))),
      child: Row(
        children: [
          Text('Commentaires', style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text)),
          if (count > 0) ...[const SizedBox(width: 8), MutedText('$count')],
        ],
      ),
    );
  }
}
