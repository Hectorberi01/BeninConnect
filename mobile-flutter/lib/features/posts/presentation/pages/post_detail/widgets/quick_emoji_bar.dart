import 'package:flutter/material.dart';

/// Emojis à insérer d'un appui dans le commentaire.
class QuickEmojiBar extends StatelessWidget {
  const QuickEmojiBar({super.key, required this.onPicked});

  static const emojis = ['❤️', '🙌', '🔥', '👏', '😢', '😍', '😮', '😂'];

  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final emoji in emojis)
            Semantics(
              button: true,
              label: 'Ajouter $emoji',
              child: GestureDetector(
                onTap: () => onPicked(emoji),
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
        ],
      ),
    );
  }
}
