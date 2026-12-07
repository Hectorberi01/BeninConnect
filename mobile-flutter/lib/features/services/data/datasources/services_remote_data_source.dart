import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/services/data/models/provider_model.dart';
import 'package:beninconnect/features/services/data/models/service_catalog_model.dart';
import 'package:beninconnect/features/services/data/models/service_request_model.dart';
import 'package:beninconnect/features/services/domain/entities/document_kind.dart';
import 'package:beninconnect/features/services/domain/entities/local_document.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/new_service_request.dart';
import 'package:beninconnect/features/services/domain/entities/offering_input.dart';
import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';
import 'package:beninconnect/features/services/domain/entities/provider_document.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/entities/provider_page.dart';
import 'package:beninconnect/features/services/domain/entities/request_action.dart';
import 'package:beninconnect/features/services/domain/entities/review_page.dart';
import 'package:beninconnect/features/services/domain/entities/service_category.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/entities/service_report_target.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_item.dart';
import 'package:beninconnect/features/services/domain/entities/service_search_filter.dart';
import 'package:beninconnect/features/services/domain/entities/services_info.dart';
import 'package:dio/dio.dart';

/// API api/services.
class ServicesRemoteDataSource {
  ServicesRemoteDataSource(this._api);

  final ApiClient _api;

  static const pageSize = 20;
  static const _imageTimeout = Duration(seconds: 90);
  static const _documentTimeout = Duration(minutes: 2);

  Map<String, Object?> _map(Object? json) => json! as Map<String, Object?>;

  Future<List<ServiceCategory>> categories() async => ServiceCatalogModel.categories(await _api.get('api/services/categories'));

  Future<ServicesInfo> info() async => ServiceCatalogModel.info(_map(await _api.get('api/services/info')));

  Future<ProviderPage> search(ServiceSearchFilter f, String? cursor) async {
    final city = f.city;
    final query = f.query?.trim() ?? '';
    return ProviderModel.page(
      _map(
        await _api.get('api/services/search', query: {
          'categoryId': ?f.categoryId,
          'q': ?(query.isEmpty ? null : query),
          'lat': ?city?.lat.toString(),
          'lng': ?city?.lng.toString(),
          'radiusKm': ?(city == null ? null : '${f.radiusKm}'),
          'atHome': ?(f.atHome ? 'true' : null),
          'minRating': ?(f.minRating4 ? '4' : null),
          'priceMax': ?f.priceMax?.toString(),
          'verifiedOnly': ?(f.verifiedOnly ? 'true' : null),
          'sort': f.effectiveSort.apiValue,
          'cursor': ?cursor,
          'take': '$pageSize',
        }),
      ),
    );
  }

  Future<ProviderDetail> provider(String id) async => ProviderModel.detail(_map(await _api.get('api/services/providers/$id')));

  Future<ReviewPage> reviews(String id, String? cursor) async =>
      ProviderModel.reviewPage(_map(await _api.get('api/services/providers/$id/reviews', query: {'cursor': ?cursor})));

  Future<void> setFavorite(String id, {required bool favorite}) async {
    final path = 'api/services/providers/$id/favorite';
    await (favorite ? _api.post(path) : _api.delete(path));
  }

  Future<List<ProviderCard>> favorites() async => ProviderModel.cards(await _api.get('api/services/favorites'));

  Future<MyProvider?> mine() async {
    final profile = _map(await _api.get('api/services/me'))['profile'];
    return profile == null ? null : ProviderModel.mine(_map(profile));
  }

  Future<MyProvider> saveMine(ProviderInput input, {required bool qualificationDeclared}) async => ProviderModel.mine(
        _map(
          await _api.put('api/services/me', body: {
            'profile': ProviderModel.inputToJson(input),
            'qualificationDeclared': qualificationDeclared,
          }),
        ),
      );

  Future<MyProvider> submitMine() async => ProviderModel.mine(_map(await _api.post('api/services/me/submit')));

  Future<ServiceOffering> saveOffering(String? id, OfferingInput input) async {
    final body = ServiceRequestModel.offeringToJson(input);
    final json = id == null
        ? await _api.post('api/services/me/offerings', body: body)
        : await _api.put('api/services/me/offerings/$id', body: body);
    return ProviderModel.offering(_map(json));
  }

  Future<void> deleteOffering(String id) => _api.delete('api/services/me/offerings/$id');

  Future<String> uploadImage(LocalPhoto photo) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(photo.path, filename: photo.fileName, contentType: DioMediaType.parse(photo.mimeType)),
    });
    return _map(await _api.upload('api/services/images', form, timeout: _imageTimeout))['path']! as String;
  }

  Future<ProviderDocument> uploadDocument(DocumentKind kind, LocalDocument file) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: file.name, contentType: DioMediaType.parse(file.mimeType)),
      'kind': kind.apiValue,
    });
    return ProviderModel.document(_map(await _api.upload('api/services/me/documents', form, timeout: _documentTimeout)));
  }

  Future<void> deleteDocument(String id) => _api.delete('api/services/me/documents/$id');

  Future<ServiceRequestItem> createRequest(NewServiceRequest r) async =>
      ServiceRequestModel.item(_map(await _api.post('api/services/requests', body: ServiceRequestModel.newRequestToJson(r))));

  Future<List<ServiceRequestItem>> requests({required bool asProvider}) async =>
      ServiceRequestModel.items(await _api.get('api/services/requests', query: {'role': asProvider ? 'Provider' : 'Client'}));

  Future<ServiceRequestItem> request(String id) async => ServiceRequestModel.item(_map(await _api.get('api/services/requests/$id')));

  Future<ServiceRequestItem> respond(String id, RequestAction action, String? reason) async => ServiceRequestModel.item(
        _map(
          await _api.post(
            'api/services/requests/$id/${action.apiValue}',
            body: action == RequestAction.decline ? {'reason': reason} : const <String, Object?>{},
          ),
        ),
      );

  Future<void> review(String requestId, int rating, String? comment) =>
      _api.post('api/services/requests/$requestId/review', body: {'rating': rating, 'comment': comment});

  Future<void> reply(String reviewId, String reply) => _api.post('api/services/reviews/$reviewId/reply', body: {'reply': reply});

  Future<void> report(ServiceReportTarget target, String id, String reason) =>
      _api.post('api/services/reports', body: {'targetType': target.apiValue, 'targetId': id, 'reason': reason});
}
