import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:flutter/material.dart';

/// Badge « compte officiel ».
class OfficialBadge extends StatelessWidget {
  const OfficialBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Compte officiel',
      child: Icon(Icons.verified, size: 16, color: context.colors.primary),
    );
  }
}
