import 'package:beninconnect/features/services/domain/entities/verification_level.dart';
import 'package:beninconnect/shared/widgets/app_tag.dart';
import 'package:flutter/material.dart';

/// Badge « Pro vérifié » ou « Identité vérifiée » ; rien sans vérification.
class VerificationTag extends StatelessWidget {
  const VerificationTag({super.key, required this.level});

  final VerificationLevel level;

  @override
  Widget build(BuildContext context) => switch (level) {
        VerificationLevel.none => const SizedBox.shrink(),
        VerificationLevel.pro => const AppTag(label: '✓ Pro vérifié'),
        VerificationLevel.identity => const AppTag(label: '✓ Identité vérifiée', tone: AppTagTone.neutral),
      };
}
