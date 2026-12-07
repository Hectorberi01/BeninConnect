import 'package:beninconnect/features/voyages/data/datasources/voyages_remote_data_source.dart';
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
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class VoyagesRepositoryImpl implements VoyagesRepository {
  VoyagesRepositoryImpl(this._remote);

  final VoyagesRemoteDataSource _remote;

  @override
  Future<bool> isEnabled() => _remote.isEnabled();

  @override
  Future<VoyagesInfo> getInfo() => _remote.info();

  @override
  Future<TripPage> search(TripSearchFilter filter, {String? cursor}) => _remote.search(filter, cursor);

  @override
  Future<TripDetail> getTrip(String id) => _remote.trip(id);

  @override
  Future<TripDetail> saveTrip(String? id, TripInput input) => _remote.saveTrip(id, input);

  @override
  Future<void> cancelTrip(String id) => _remote.cancelTrip(id);

  @override
  Future<List<MyTrip>> getMyTrips() => _remote.myTrips();

  @override
  Future<Booking> requestBooking(String tripId, BookingInput input) => _remote.requestBooking(tripId, input);

  @override
  Future<List<Booking>> getMyBookings() => _remote.myBookings();

  @override
  Future<Booking> respondBooking(String id, BookingAction action, {String? reason}) => _remote.respond(id, action, reason);

  @override
  Future<DeliveryCode> issueDeliveryCode(String id) => _remote.issueCode(id);

  @override
  Future<Booking> deliver(String id, String code) => _remote.deliver(id, code);

  @override
  Future<Booking> dispute(String id, String reason) => _remote.dispute(id, reason);

  @override
  Future<void> review(String bookingId, {required int rating, String? comment}) => _remote.review(bookingId, rating, comment);

  @override
  Future<VoyageStats> getStats(String userId) => _remote.stats(userId);

  @override
  Future<VoyageReviewPage> getReviews(String userId) => _remote.reviews(userId);

  @override
  Future<List<RouteAlert>> getAlerts() => _remote.alerts();

  @override
  Future<RouteAlert> createAlert(RouteAlertInput input) => _remote.createAlert(input);

  @override
  Future<void> deleteAlert(String id) => _remote.deleteAlert(id);

  @override
  Future<void> report(VoyageReportTarget target, String id, String reason) => _remote.report(target, id, reason);
}
