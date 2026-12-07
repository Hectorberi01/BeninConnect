import 'package:beninconnect/features/events/domain/entities/community_event.dart';

/// Inscription ou désinscription faite, avec l'événement à jour.
class ParticipationResult {
  const ParticipationResult({required this.isParticipating, required this.event});

  final bool isParticipating;
  final CommunityEvent event;
}
