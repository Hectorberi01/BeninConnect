import 'package:flutter/material.dart';

/// Onglet de la barre : libellé, icônes et branche du routeur.
class ShellTab {
  const ShellTab({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.branchIndex,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int branchIndex;

  /// Ordre des branches dans app_router.dart.
  static final leading = [
    const ShellTab(label: 'Accueil', icon: Icons.home_outlined, activeIcon: Icons.home, branchIndex: 0),
    const ShellTab(
      label: 'Communautés',
      icon: Icons.groups_outlined,
      activeIcon: Icons.groups,
      branchIndex: 1,
    ),
  ];

  static final trailing = [
    const ShellTab(label: 'Messages', icon: Icons.chat_outlined, activeIcon: Icons.chat, branchIndex: 2),
    const ShellTab(
      label: 'Profil',
      icon: Icons.account_circle_outlined,
      activeIcon: Icons.account_circle,
      branchIndex: 3,
    ),
  ];
}
