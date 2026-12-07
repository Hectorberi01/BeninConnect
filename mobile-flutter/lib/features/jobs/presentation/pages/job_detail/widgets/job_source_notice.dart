import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:flutter/material.dart';

/// Rappel : offre externe, candidature sur le site de la source, jamais de paiement.
class JobSourceNotice extends StatelessWidget {
  const JobSourceNotice({super.key, required this.sourceLabel});

  final String sourceLabel;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: NoticeBox(
          text: 'Offre publiée par $sourceLabel. BéninConnect l’affiche telle quelle : la candidature se fait sur '
              'le site de la source. Ne payez jamais pour obtenir un emploi.',
        ),
      );
}
