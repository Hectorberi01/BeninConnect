import 'package:beninconnect/features/voyages/domain/rules/voyage_texts.dart';
import 'package:beninconnect/shared/widgets/notice_box.dart';
import 'package:flutter/material.dart';

/// Liste des objets interdits (fournie par le serveur).
class ProhibitedNotice extends StatelessWidget {
  const ProhibitedNotice({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) =>
      NoticeBox(icon: Icons.dangerous_outlined, text: VoyageTexts.prohibited(items));
}
