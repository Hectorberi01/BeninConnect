import 'package:beninconnect/app/router/app_routes.dart';
import 'package:flutter/material.dart';

/// Raccourci coloré de l'accueil (texte blanc, contraste AA).
class ExploreShortcut {
  const ExploreShortcut({required this.icon, required this.label, required this.route, required this.color});

  final IconData icon;
  final String label;
  final String route;
  final Color color;

  /// Services, Voyages (si ouverts), Emplois, Événements.
  static List<ExploreShortcut> all({required bool voyagesEnabled}) => [
        const ExploreShortcut(
          icon: Icons.volunteer_activism_outlined,
          label: 'Services',
          route: AppRoutes.services,
          color: Color(0xFF087F5B),
        ),
        if (voyagesEnabled)
          const ExploreShortcut(icon: Icons.flight, label: 'Voyages', route: AppRoutes.voyages, color: Color(0xFF2563EB)),
        const ExploreShortcut(icon: Icons.work_outline, label: 'Emplois', route: AppRoutes.jobs, color: Color(0xFFC2410C)),
        const ExploreShortcut(
          icon: Icons.event_available_outlined,
          label: 'Événements',
          route: AppRoutes.events,
          color: Color(0xFF7C3AED),
        ),
      ];
}
