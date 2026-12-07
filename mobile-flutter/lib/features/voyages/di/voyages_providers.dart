import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/voyages/data/datasources/voyages_remote_data_source.dart';
import 'package:beninconnect/features/voyages/data/repositories/voyages_repository_impl.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';
import 'package:beninconnect/features/voyages/domain/usecases/cancel_trip.dart';
import 'package:beninconnect/features/voyages/domain/usecases/create_route_alert.dart';
import 'package:beninconnect/features/voyages/domain/usecases/delete_route_alert.dart';
import 'package:beninconnect/features/voyages/domain/usecases/deliver_booking.dart';
import 'package:beninconnect/features/voyages/domain/usecases/dispute_booking.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_my_bookings.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_my_trips.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_route_alerts.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_trip.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_voyage_reviews.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_voyage_stats.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_voyages_enabled.dart';
import 'package:beninconnect/features/voyages/domain/usecases/get_voyages_info.dart';
import 'package:beninconnect/features/voyages/domain/usecases/issue_delivery_code.dart';
import 'package:beninconnect/features/voyages/domain/usecases/report_voyage.dart';
import 'package:beninconnect/features/voyages/domain/usecases/request_booking.dart';
import 'package:beninconnect/features/voyages/domain/usecases/respond_booking.dart';
import 'package:beninconnect/features/voyages/domain/usecases/review_booking.dart';
import 'package:beninconnect/features/voyages/domain/usecases/save_trip.dart';
import 'package:beninconnect/features/voyages/domain/usecases/search_trips.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final voyagesRepositoryProvider = Provider<VoyagesRepository>(
  (ref) => VoyagesRepositoryImpl(VoyagesRemoteDataSource(ref.watch(apiClientProvider))),
);

VoyagesRepository _repo(Ref ref) => ref.watch(voyagesRepositoryProvider);

final cancelTripProvider = Provider((ref) => CancelTrip(_repo(ref)));
final createRouteAlertProvider = Provider((ref) => CreateRouteAlert(_repo(ref)));
final deleteRouteAlertProvider = Provider((ref) => DeleteRouteAlert(_repo(ref)));
final deliverBookingProvider = Provider((ref) => DeliverBooking(_repo(ref)));
final disputeBookingProvider = Provider((ref) => DisputeBooking(_repo(ref)));
final getMyBookingsProvider = Provider((ref) => GetMyBookings(_repo(ref)));
final getMyTripsProvider = Provider((ref) => GetMyTrips(_repo(ref)));
final getRouteAlertsProvider = Provider((ref) => GetRouteAlerts(_repo(ref)));
final getTripProvider = Provider((ref) => GetTrip(_repo(ref)));
final getVoyageReviewsProvider = Provider((ref) => GetVoyageReviews(_repo(ref)));
final getVoyageStatsProvider = Provider((ref) => GetVoyageStats(_repo(ref)));
final getVoyagesEnabledProvider = Provider((ref) => GetVoyagesEnabled(_repo(ref)));
final getVoyagesInfoProvider = Provider((ref) => GetVoyagesInfo(_repo(ref)));
final issueDeliveryCodeProvider = Provider((ref) => IssueDeliveryCode(_repo(ref)));
final reportVoyageProvider = Provider((ref) => ReportVoyage(_repo(ref)));
final requestBookingProvider = Provider((ref) => RequestBooking(_repo(ref)));
final respondBookingProvider = Provider((ref) => RespondBooking(_repo(ref)));
final reviewBookingProvider = Provider((ref) => ReviewBooking(_repo(ref)));
final saveTripProvider = Provider((ref) => SaveTrip(_repo(ref)));
final searchTripsProvider = Provider((ref) => SearchTrips(_repo(ref)));
