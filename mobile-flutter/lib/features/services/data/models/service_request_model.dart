import 'package:beninconnect/features/services/data/models/service_json.dart';
import 'package:beninconnect/features/services/domain/entities/new_service_request.dart';
import 'package:beninconnect/features/services/domain/entities/offering_input.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';

/// Conversion JSON des demandes et des offres saisies.
abstract final class ServiceRequestModel {
  static ServiceRequestItem item(Map<String, Object?> j) => ServiceRequestItem(
        id: j.str('id'),
        status: ServiceRequestStatus.fromApi(j['status']),
        offeringTitle: j.str('offeringTitle'),
        providerId: j.str('providerId'),
        providerName: j.str('providerName'),
        providerPhoto: j.optStr('providerPhoto'),
        clientName: j.str('clientName'),
        message: j.str('message'),
        preferredDate: j.optDate('preferredDate'),
        city: j.optStr('city'),
        conversationId: j.optStr('conversationId'),
        declineReason: j.optStr('declineReason'),
        createdAt: j.date('createdAt'),
        providerPhone: j.optStr('providerPhone'),
        isProvider: j.flag('isProvider'),
        canReview: j.flag('canReview'),
      );

  static List<ServiceRequestItem> items(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(item).toList();

  /// Date seule, AAAA-MM-JJ.
  static String day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Map<String, Object?> newRequestToJson(NewServiceRequest r) => {
        'offeringId': r.offeringId,
        'message': r.message,
        'preferredDate': r.preferredDate == null ? null : day(r.preferredDate!),
        'city': r.city,
      };

  static Map<String, Object?> offeringToJson(OfferingInput o) => {
        'categoryId': o.categoryId,
        'title': o.title,
        'description': o.description,
        'priceType': o.priceType.apiValue,
        'priceAmount': o.priceAmount,
        'durationMinutes': o.durationMinutes,
        'images': o.images,
        'isActive': o.isActive,
      };
}
