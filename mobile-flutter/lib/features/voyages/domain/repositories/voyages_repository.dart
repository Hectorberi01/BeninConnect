import 'package:beninconnect/features/voyages/domain/entities/booking.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_action.dart';
import 'package:beninconnect/features/voyages/domain/entities/booking_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/delivery_code.dart';
import 'package:beninconnect/features/voyages/domain/entities/my_trip.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert.dart';
import 'package:beninconnect/features/voyages/domain/entities/route_alert_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_detail.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_input.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_page.dart';
import 'package:beninconnect/features/voyages/domain/entities/trip_search_filter.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_report_target.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_review_page.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyage_stats.dart';
import 'package:beninconnect/features/voyages/domain/entities/voyages_info.dart';

/// Voyages entre membres (kilos libres ; aucun paiement dans l'app).
abstract interface class VoyagesRepository {
  /// Module Voyages ouvert sur le serveur.
  Future<bool> isEnabled();

  Future<VoyagesInfo> getInfo();

  Future<TripPage> search(TripSearchFilter filter, {String? cursor});

  Future<TripDetail> getTrip(String id);

  /// id null : nouveau trajet.
  Future<TripDetail> saveTrip(String? id, TripInput input);

  Future<void> cancelTrip(String id);

  Future<List<MyTrip>> getMyTrips();

  Future<Booking> requestBooking(String tripId, BookingInput input);

  Future<List<Booking>> getMyBookings();

  Future<Booking> respondBooking(String id, BookingAction action, {String? reason});

  /// Nouveau code : l'ancien ne fonctionne plus.
  Future<DeliveryCode> issueDeliveryCode(String id);

  Future<Booking> deliver(String id, String code);

  Future<Booking> dispute(String id, String reason);

  Future<void> review(String bookingId, {required int rating, String? comment});

  Future<VoyageStats> getStats(String userId);

  Future<VoyageReviewPage> getReviews(String userId);

  Future<List<RouteAlert>> getAlerts();

  Future<RouteAlert> createAlert(RouteAlertInput input);

  Future<void> deleteAlert(String id);

  Future<void> report(VoyageReportTarget target, String id, String reason);
}
