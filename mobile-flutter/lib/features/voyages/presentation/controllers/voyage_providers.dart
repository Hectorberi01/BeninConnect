import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/my_trip.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_review_page.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_stats.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyages_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Textes et limites du module, gardés pendant la session.
final voyagesInfoProvider = FutureProvider<VoyagesInfo>((ref) => ref.watch(getVoyagesInfoProvider)());

final tripProvider = FutureProvider.autoDispose.family<TripDetail, String>((ref, id) => ref.watch(getTripProvider)(id));

/// Mes trajets avec les réservations reçues.
final myTripsProvider = FutureProvider.autoDispose<List<MyTrip>>((ref) => ref.watch(getMyTripsProvider)());

/// Mes envois (réservations faites comme expéditeur).
final myBookingsProvider = FutureProvider.autoDispose<List<Booking>>((ref) => ref.watch(getMyBookingsProvider)());

final routeAlertsProvider = FutureProvider.autoDispose<List<RouteAlert>>((ref) => ref.watch(getRouteAlertsProvider)());

final voyageStatsProvider = FutureProvider.autoDispose.family<VoyageStats, String>(
  (ref, userId) => ref.watch(getVoyageStatsProvider)(userId),
);

final voyageReviewsProvider = FutureProvider.autoDispose.family<VoyageReviewPage, String>(
  (ref, userId) => ref.watch(getVoyageReviewsProvider)(userId),
);
