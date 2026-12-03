import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';

/// Avatar rond : photo de profil ou initiales sur la couleur du membre.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initials,
    required this.color,
    this.imagePath,
    this.size = 44,
    this.onTap,
  });

  final String initials;
  final Color color;
  final String? imagePath;
  final double size;
  final VoidCallback? onTap;

  bool get _hasPhoto => imagePath != null && imagePath!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: AppShadows.depth(context.colors),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_hasPhoto)
            AppImage(path: imagePath)
          else
            Center(
              child: Text(
                initials,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: size * 0.38,
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: _hasPhoto ? 0.25 : 0.45),
                  Colors.white.withValues(alpha: 0),
                  Colors.black.withValues(alpha: _hasPhoto ? 0.08 : 0.18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return avatar;
    return Semantics(
      button: true,
      label: 'Profil $initials',
      child: GestureDetector(onTap: onTap, child: avatar),
    );
  }
}
