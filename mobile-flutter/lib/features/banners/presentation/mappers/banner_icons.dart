import 'package:flutter/material.dart';

/// Icônes Material des boutons de bannière (la console envoie des noms Material Community).
abstract final class BannerIcons {
  static const _icons = <String, IconData>{
    'account-group-outline': Icons.groups_outlined,
    'briefcase-outline': Icons.work_outline,
    'airplane': Icons.flight,
    'airplane-search': Icons.travel_explore,
    'airplane-takeoff': Icons.flight_takeoff,
    'calendar-month-outline': Icons.calendar_month_outlined,
    'calendar-star': Icons.event_available_outlined,
    'magnify': Icons.search,
    'account-wrench-outline': Icons.engineering_outlined,
    'hand-heart-outline': Icons.volunteer_activism_outlined,
    'plus': Icons.add,
    'plus-circle-outline': Icons.add_circle_outline,
    'pencil-outline': Icons.edit_outlined,
    'bell-outline': Icons.notifications_none,
    'open-in-new': Icons.open_in_new,
    'information-outline': Icons.info_outline,
  };

  static IconData of(String name) => _icons[name] ?? Icons.arrow_forward;
}
