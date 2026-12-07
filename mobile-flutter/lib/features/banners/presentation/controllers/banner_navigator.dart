import 'package:beninconnect/core/utils/external_links.dart';
import 'package:beninconnect/features/banners/domain/entities/banner_destination.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Ouvre la destination d'une bannière.
abstract final class BannerNavigator {
  static void open(BuildContext context, BannerDestination destination) => switch (destination) {
        ScreenDestination(:final route) => context.push(route),
        LinkDestination(:final url) => ExternalLinks.open(url),
      };
}
