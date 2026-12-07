import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// « Aujourd'hui », « Hier », « Mardi 3 décembre 2026 ».
class DaySeparator extends StatelessWidget {
  const DaySeparator({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(child: MutedText(label)),
    );
  }
}
