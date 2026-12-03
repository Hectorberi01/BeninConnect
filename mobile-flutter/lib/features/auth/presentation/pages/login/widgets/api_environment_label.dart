import 'package:beninconnect/core/config/app_config.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Adresse de l'API utilisée (affichée hors production).
class ApiEnvironmentLabel extends StatelessWidget {
  const ApiEnvironmentLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 16),
      child: MutedText(
        'API : ${AppConfig.apiUrl}',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12),
      ),
    );
  }
}
