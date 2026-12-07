import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/banners/domain/entities/banner_destination.dart';

/// Cibles des bannières ; une clé inconnue (console plus récente que l'app) est ignorée.
abstract final class BannerTargets {
  static final _screens = <String, String>{
    'communities': AppRoutes.communities,
    'community.new': AppRoutes.newCommunityPath,
    'jobs': AppRoutes.jobs,
    'events': AppRoutes.events,
    'event.new': AppRoutes.newEventPath,
    'services': AppRoutes.services,
    'services.offer': AppRoutes.providerSpace,
    'voyages': AppRoutes.voyages,
    'voyages.publish': AppRoutes.tripPublishPath,
    'post.new': AppRoutes.newPostPath,
    'search': AppRoutes.search,
    'notifications': AppRoutes.notifications,
  };

  /// Null : cible inconnue, ou Voyages fermé.
  static BannerDestination? resolve(String target, {required bool voyagesEnabled}) {
    if (RegExp(r'^https://\S+$').hasMatch(target)) return LinkDestination(target);
    if (target.startsWith('voyages') && !voyagesEnabled) return null;
    final route = _screens[target];
    return route == null ? null : ScreenDestination(route);
  }
}
