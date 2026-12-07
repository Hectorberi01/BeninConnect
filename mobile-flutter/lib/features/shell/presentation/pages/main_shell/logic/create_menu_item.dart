import 'package:beninconnect/app/router/app_routes.dart';
import 'package:flutter/material.dart';

/// Entrée du menu « Créer » ; route null : pas encore portée.
class CreateMenuItem {
  const CreateMenuItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    this.route,
    this.isVoyage = false,
  });

  final String title;

  /// Lu par les lecteurs d'écran.
  final String description;
  final IconData icon;
  final Color accent;
  final String? route;

  /// Affichée seulement si le module Voyages est ouvert.
  final bool isVoyage;

  /// Entrées proposées, de gauche à droite sur l'arc.
  static List<CreateMenuItem> available({required bool voyagesEnabled}) =>
      [for (final item in all) if (voyagesEnabled || !item.isVoyage) item];

  static const all = [
    CreateMenuItem(
      title: 'Publication',
      description: 'Texte, photos ou vidéo',
      icon: Icons.edit_square,
      accent: Color(0xFF1F7A55),
      route: AppRoutes.newPostPath,
    ),
    CreateMenuItem(
      title: 'Événement',
      description: 'Organiser une rencontre, un atelier ou une activité',
      icon: Icons.event_available_outlined,
      accent: Color(0xFF7C4DDB),
      route: AppRoutes.newEventPath,
    ),
    CreateMenuItem(
      title: 'Voyage',
      description: 'Proposer vos kilos libres',
      icon: Icons.flight_takeoff,
      accent: Color(0xFF1F7A6A),
      route: AppRoutes.tripPublishPath,
      isVoyage: true,
    ),
    CreateMenuItem(
      title: 'Service',
      description: 'Proposer vos services aux membres',
      icon: Icons.volunteer_activism_outlined,
      accent: Color(0xFFEA7A1E),
      route: AppRoutes.providerSpace,
    ),
    CreateMenuItem(
      title: 'Communauté',
      description: 'Rassembler des membres autour d’un thème',
      icon: Icons.groups_outlined,
      accent: Color(0xFF0E7490),
      route: AppRoutes.newCommunityPath,
    ),
  ];
}
