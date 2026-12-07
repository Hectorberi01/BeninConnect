import 'package:beninconnect/features/voyages/presentation/controllers/voyage_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Recharge trajets et réservations après une action.
abstract final class VoyagesRefresh {
  static void all(WidgetRef ref) => ref
    ..invalidate(tripProvider)
    ..invalidate(myTripsProvider)
    ..invalidate(myBookingsProvider)
    ..invalidate(voyageStatsProvider);
}
