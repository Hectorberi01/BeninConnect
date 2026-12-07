import 'package:flutter/material.dart';

/// Couverture et avatar centré qui la chevauche.
class ProfileEditHeader extends StatelessWidget {
  const ProfileEditHeader({super.key, required this.cover, required this.avatar});

  static const _coverHeight = 140.0;
  static const _overlap = 46.0;

  final Widget cover;
  final Widget avatar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _coverHeight - _overlap + 140,
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, child: cover),
          Positioned(top: _coverHeight - _overlap, left: 0, right: 0, child: Center(child: avatar)),
        ],
      ),
    );
  }
}
