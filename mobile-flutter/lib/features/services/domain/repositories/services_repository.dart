import 'package:beninconnect/features/media/domain/entities/local_photo.dart';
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

/// Services entre membres (mise en relation, aucun paiement dans l'app).
abstract interface class ServicesRepository {
  Future<List<ServiceCategory>> getCategories();

  Future<ServicesInfo> getInfo();

  Future<ProviderPage> search(ServiceSearchFilter filter, {String? cursor});

  Future<ProviderDetail> getProvider(String id);

  Future<ReviewPage> getReviews(String providerId, {String? cursor});

  Future<void> setFavorite(String providerId, {required bool favorite});

  Future<List<ProviderCard>> getFavorites();

  /// Null : pas encore de profil prestataire.
  Future<MyProvider?> getMyProvider();

  Future<MyProvider> saveMyProvider(ProviderInput input, {required bool qualificationDeclared});

  /// Envoi en vérification.
  Future<MyProvider> submitMyProvider();

  /// id null : nouvelle offre.
  Future<ServiceOffering> saveOffering(String? id, OfferingInput input);

  Future<void> deleteOffering(String id);

  /// Renvoie le chemin enregistré (uploads/…).
  Future<String> uploadImage(LocalPhoto photo);

  Future<ProviderDocument> uploadDocument(DocumentKind kind, LocalDocument file);

  Future<void> deleteDocument(String id);

  Future<ServiceRequestItem> createRequest(NewServiceRequest request);

  /// asProvider : demandes reçues, sinon envoyées.
  Future<List<ServiceRequestItem>> getRequests({required bool asProvider});

  /// Lue par le prestataire : la demande passe en « vue ».
  Future<ServiceRequestItem> getRequest(String id);

  Future<ServiceRequestItem> respond(String id, RequestAction action, {String? reason});

  Future<void> review(String requestId, {required int rating, String? comment});

  Future<void> replyToReview(String reviewId, String reply);

  Future<void> report(ServiceReportTarget target, String id, String reason);
}
