import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Note de 1 à 5 étoiles à toucher.
class StarPicker extends StatelessWidget {
  const StarPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.warning;
    return Semantics(
      label: 'Note : $value sur 5',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              tooltip: '$i étoile${i > 1 ? 's' : ''}',
              iconSize: 40,
              icon: Icon(value >= i ? Icons.star : Icons.star_border, color: color),
              onPressed: () => onChanged(i),
            ),
        ],
      ),
    );
  }
}
