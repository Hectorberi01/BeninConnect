import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/services/domain/rules/service_texts.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_person.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:flutter/material.dart';

/// Avatar d'un membre des voyages (photo ou initiales sur sa couleur).
class VoyagePersonAvatar extends StatelessWidget {
  const VoyagePersonAvatar({super.key, required this.person, this.size = 40});

  final VoyagePerson person;
  final double size;

  @override
  Widget build(BuildContext context) => AppAvatar(
        initials: ServiceTexts.initials(person.name.replaceAll(RegExp(r'\(.*\)'), '')),
        color: ColorParser.fromHex(person.avatarColor),
        imagePath: person.avatarImage,
        size: size,
      );
}
