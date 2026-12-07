import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// « Awa est en train d'écrire… » sous le dernier message.
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key, required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Text(
        "$firstName est en train d'écrire…",
        style: AppTextStyles.caption.copyWith(color: context.colors.textSecondary, fontStyle: FontStyle.italic),
      ),
    );
  }
}
