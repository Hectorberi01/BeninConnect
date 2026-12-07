import 'package:flutter/material.dart';

/// Icônes Material des catégories (le serveur envoie des noms Material Community).
abstract final class CategoryIcons {
  static const _icons = <String, IconData>{
    'baby-face-outline': Icons.child_care_outlined,
    'book-open-variant': Icons.menu_book_outlined,
    'briefcase-outline': Icons.work_outline,
    'cake-variant': Icons.cake_outlined,
    'face-woman': Icons.face_3_outlined,
    'face-woman-shimmer': Icons.face_retouching_natural,
    'file-document-outline': Icons.description_outlined,
    'flower-outline': Icons.local_florist_outlined,
    'format-paint': Icons.format_paint_outlined,
    'hair-dryer': Icons.content_cut,
    'hammer-screwdriver': Icons.handyman_outlined,
    'hand-back-left': Icons.back_hand_outlined,
    'hand-heart-outline': Icons.volunteer_activism_outlined,
    'home-outline': Icons.home_outlined,
    'human-cane': Icons.elderly,
    'music-circle': Icons.music_note_outlined,
    'package-variant': Icons.inventory_2_outlined,
    'party-popper': Icons.celebration_outlined,
    'pipe-wrench': Icons.plumbing,
    'school-outline': Icons.school_outlined,
    'silverware-fork-knife': Icons.restaurant,
    'toolbox-outline': Icons.home_repair_service_outlined,
    'translate-variant': Icons.translate,
    'truck-delivery': Icons.local_shipping_outlined,
    'truck-outline': Icons.local_shipping_outlined,
  };

  static IconData of(String name) => _icons[name] ?? Icons.handshake_outlined;
}
