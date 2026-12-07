import 'package:flutter/material.dart';

/// Compteur « 2 / 5 » et bouton de fermeture.
class PhotoViewerTopBar extends StatelessWidget {
  const PhotoViewerTopBar({super.key, required this.index, required this.count, required this.onClose});

  final int index;
  final int count;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 8, 16, 0),
      child: Row(
        children: [
          if (count > 1)
            Text(
              '${index + 1} / $count',
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
            ),
          const Spacer(),
          DecoratedBox(
            decoration: const BoxDecoration(color: Color(0x26FFFFFF), shape: BoxShape.circle),
            child: IconButton(
              tooltip: 'Fermer',
              onPressed: onClose,
              icon: const Icon(Icons.close, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
