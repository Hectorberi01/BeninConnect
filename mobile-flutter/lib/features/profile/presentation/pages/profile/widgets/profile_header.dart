import 'package:beninconnect/features/profile/presentation/pages/profile/widgets/profile_avatar.dart';
import 'package:flutter/material.dart';

/// Couverture et avatar qui la chevauche.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.cover, required this.avatar, required this.coverHeight});

  /// Hauteur de l'avatar qui dépasse sous la couverture.
  static const overlap = (ProfileAvatar.size + 8) / 2;

  final Widget cover;
  final Widget avatar;
  final double coverHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: coverHeight + overlap,
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, height: coverHeight, child: cover),
          Positioned(left: 16, bottom: 0, child: avatar),
        ],
      ),
    );
  }
}
