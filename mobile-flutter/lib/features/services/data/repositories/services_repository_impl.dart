import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
import 'package:beninconnect/features/services/data/datasources/services_remote_data_source.dart';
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
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';

class ServicesRepositoryImpl implements ServicesRepository {
  ServicesRepositoryImpl(this._remote);

  final ServicesRemoteDataSource _remote;

  @override
  Future<List<ServiceCategory>> getCategories() => _remote.categories();

  @override
  Future<ServicesInfo> getInfo() => _remote.info();

  @override
  Future<ProviderPage> search(ServiceSearchFilter filter, {String? cursor}) => _remote.search(filter, cursor);

  @override
  Future<ProviderDetail> getProvider(String id) => _remote.provider(id);

  @override
  Future<ReviewPage> getReviews(String providerId, {String? cursor}) => _remote.reviews(providerId, cursor);

  @override
  Future<void> setFavorite(String providerId, {required bool favorite}) =>
      _remote.setFavorite(providerId, favorite: favorite);

  @override
  Future<List<ProviderCard>> getFavorites() => _remote.favorites();

  @override
  Future<MyProvider?> getMyProvider() => _remote.mine();

  @override
  Future<MyProvider> saveMyProvider(ProviderInput input, {required bool qualificationDeclared}) =>
      _remote.saveMine(input, qualificationDeclared: qualificationDeclared);

  @override
  Future<MyProvider> submitMyProvider() => _remote.submitMine();

  @override
  Future<ServiceOffering> saveOffering(String? id, OfferingInput input) => _remote.saveOffering(id, input);

  @override
  Future<void> deleteOffering(String id) => _remote.deleteOffering(id);

  @override
  Future<String> uploadImage(LocalPhoto photo) => _remote.uploadImage(photo);

  @override
  Future<ProviderDocument> uploadDocument(DocumentKind kind, LocalDocument file) => _remote.uploadDocument(kind, file);

  @override
  Future<void> deleteDocument(String id) => _remote.deleteDocument(id);

  @override
  Future<ServiceRequestItem> createRequest(NewServiceRequest request) => _remote.createRequest(request);

  @override
  Future<List<ServiceRequestItem>> getRequests({required bool asProvider}) => _remote.requests(asProvider: asProvider);

  @override
  Future<ServiceRequestItem> getRequest(String id) => _remote.request(id);

  @override
  Future<ServiceRequestItem> respond(String id, RequestAction action, {String? reason}) =>
      _remote.respond(id, action, reason);

  @override
  Future<void> review(String requestId, {required int rating, String? comment}) =>
      _remote.review(requestId, rating, comment);

  @override
  Future<void> replyToReview(String reviewId, String reply) => _remote.reply(reviewId, reply);

  @override
  Future<void> report(ServiceReportTarget target, String id, String reason) => _remote.report(target, id, reason);
}
