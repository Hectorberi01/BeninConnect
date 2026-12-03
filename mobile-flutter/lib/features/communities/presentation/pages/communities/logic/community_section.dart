import 'package:beninconnect/features/communities/domain/entities/community.dart';

/// Groupe de communautés sous un titre (« Mes communautés », « Résultats »…).
class CommunitySection {
  const CommunitySection({required this.title, required this.communities});

  final String title;
  final List<Community> communities;
}
