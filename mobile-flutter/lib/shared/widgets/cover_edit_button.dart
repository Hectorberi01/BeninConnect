import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Bouton « Couverture » posé sur une photo de couverture.
class CoverEditButton extends StatelessWidget {
  const CoverEditButton({super.key, required this.onPressed, this.isUploading = false});

  final VoidCallback onPressed;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Changer la photo de couverture',
      child: GestureDetector(
        onTap: isUploading ? null : onPressed,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: const Color(0x73000000), borderRadius: BorderRadius.circular(17)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isUploading)
                const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              else
                const Icon(Icons.photo_camera_outlined, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text('Couverture', style: AppTextStyles.label.copyWith(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
