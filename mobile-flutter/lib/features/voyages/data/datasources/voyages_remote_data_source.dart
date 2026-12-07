import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/voyages/data/models/voyage_model.dart';
import 'package:beninconnect/features/voyages/domain/rules/trip_day.dart';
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

/// API api/trips et api/bookings.
class VoyagesRemoteDataSource {
  VoyagesRemoteDataSource(this._api);

  final ApiClient _api;

  static const pageSize = 20;

  Map<String, Object?> _map(Object? json) => json! as Map<String, Object?>;

  Future<bool> isEnabled() async => _map(await _api.get('api/trips/status'))['enabled'] == true;

  Future<VoyagesInfo> info() async => VoyageModel.info(_map(await _api.get('api/trips/info')));

  Future<TripPage> search(TripSearchFilter f, String? cursor) async {
    String? country(String? c) => c == null || c.isEmpty ? null : c;
    return VoyageModel.page(
      _map(
        await _api.get('api/trips', query: {
          'from': ?country(f.from?.country),
          'fromCity': ?f.from?.city,
          'to': ?country(f.to?.country),
          'toCity': ?f.to?.city,
          'before': ?(f.before == null ? null : TripDay.toApi(f.before!)),
          'category': ?f.category?.apiValue,
          'cursor': ?cursor,
          'take': '$pageSize',
        }),
      ),
    );
  }

  Future<TripDetail> trip(String id) async => VoyageModel.detail(_map(await _api.get('api/trips/$id')));

  Future<TripDetail> saveTrip(String? id, TripInput input) async {
    final body = VoyageModel.tripToJson(input);
    final json = id == null ? await _api.post('api/trips', body: body) : await _api.put('api/trips/$id', body: body);
    return VoyageModel.detail(_map(json));
  }

  Future<void> cancelTrip(String id) => _api.post('api/trips/$id/cancel');

  Future<List<MyTrip>> myTrips() async => VoyageModel.myTrips(await _api.get('api/trips/mine'));

  Future<Booking> requestBooking(String tripId, BookingInput input) async =>
      VoyageModel.booking(_map(await _api.post('api/trips/$tripId/bookings', body: VoyageModel.bookingToJson(input))));

  Future<List<Booking>> myBookings() async => VoyageModel.bookings(await _api.get('api/bookings/mine'));

  Future<Booking> respond(String id, BookingAction action, String? reason) async => VoyageModel.booking(
        _map(
          await _api.post(
            'api/bookings/$id/${action.apiValue}',
            body: action == BookingAction.decline ? {'reason': reason} : const <String, Object?>{},
          ),
        ),
      );

  Future<DeliveryCode> issueCode(String id) async => VoyageModel.code(_map(await _api.post('api/bookings/$id/code')));

  Future<Booking> deliver(String id, String code) async =>
      VoyageModel.booking(_map(await _api.post('api/bookings/$id/deliver', body: {'code': code})));

  Future<Booking> dispute(String id, String reason) async =>
      VoyageModel.booking(_map(await _api.post('api/bookings/$id/dispute', body: {'reason': reason})));

  Future<void> review(String id, int rating, String? comment) =>
      _api.post('api/bookings/$id/review', body: {'rating': rating, 'comment': comment});

  Future<VoyageStats> stats(String userId) async => VoyageModel.stats(_map(await _api.get('api/trips/users/$userId/stats')));

  Future<VoyageReviewPage> reviews(String userId) async =>
      VoyageModel.reviews(_map(await _api.get('api/trips/users/$userId/reviews')));

  Future<List<RouteAlert>> alerts() async => VoyageModel.alerts(await _api.get('api/trips/alerts'));

  Future<RouteAlert> createAlert(RouteAlertInput input) async =>
      VoyageModel.alert(_map(await _api.post('api/trips/alerts', body: VoyageModel.alertToJson(input))));

  Future<void> deleteAlert(String id) => _api.delete('api/trips/alerts/$id');

  Future<void> report(VoyageReportTarget target, String id, String reason) =>
      _api.post('api/trips/reports', body: {'targetType': target.apiValue, 'targetId': id, 'reason': reason});
}
