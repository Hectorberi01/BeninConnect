import 'package:flutter/material.dart';

/// Logo « B » de BéninConnect.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 64,
    required this.background,
    required this.foreground,
  });

  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: Text(
        'B',
        style: TextStyle(color: foreground, fontSize: size * 0.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
