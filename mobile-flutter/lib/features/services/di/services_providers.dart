import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/media/di/media_providers.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:beninconnect/features/services/data/datasources/services_remote_data_source.dart';
import 'package:beninconnect/features/services/data/repositories/document_picker_repository_impl.dart';
import 'package:beninconnect/features/services/data/repositories/services_repository_impl.dart';
import 'package:beninconnect/features/services/domain/repositories/document_picker_repository.dart';
import 'package:beninconnect/features/services/domain/repositories/services_repository.dart';
import 'package:beninconnect/features/services/domain/usecases/create_service_request.dart';
import 'package:beninconnect/features/services/domain/usecases/delete_offering.dart';
import 'package:beninconnect/features/services/domain/usecases/delete_provider_document.dart';
import 'package:beninconnect/features/services/domain/usecases/get_favorite_providers.dart';
import 'package:beninconnect/features/services/domain/usecases/get_my_provider.dart';
import 'package:beninconnect/features/services/domain/usecases/get_provider.dart';
import 'package:beninconnect/features/services/domain/usecases/get_provider_reviews.dart';
import 'package:beninconnect/features/services/domain/usecases/get_service_categories.dart';
import 'package:beninconnect/features/services/domain/usecases/get_service_requests.dart';
import 'package:beninconnect/features/services/domain/usecases/get_services_info.dart';
import 'package:beninconnect/features/services/domain/usecases/mark_service_request_viewed.dart';
import 'package:beninconnect/features/services/domain/usecases/pick_and_upload_service_photo.dart';
import 'package:beninconnect/features/services/domain/usecases/pick_provider_document.dart';
import 'package:beninconnect/features/services/domain/usecases/reply_service_review.dart';
import 'package:beninconnect/features/services/domain/usecases/report_service.dart';
import 'package:beninconnect/features/services/domain/usecases/respond_service_request.dart';
import 'package:beninconnect/features/services/domain/usecases/review_service.dart';
import 'package:beninconnect/features/services/domain/usecases/save_my_provider.dart';
import 'package:beninconnect/features/services/domain/usecases/save_offering.dart';
import 'package:beninconnect/features/services/domain/usecases/search_providers.dart';
import 'package:beninconnect/features/services/domain/usecases/set_provider_favorite.dart';
import 'package:beninconnect/features/services/domain/usecases/submit_my_provider.dart';
import 'package:beninconnect/features/services/domain/usecases/upload_provider_document.dart';
import 'package:beninconnect/features/services/domain/usecases/upload_service_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final servicesRepositoryProvider = Provider<ServicesRepository>(
  (ref) => ServicesRepositoryImpl(ServicesRemoteDataSource(ref.watch(apiClientProvider))),
);

final documentPickerRepositoryProvider = Provider<DocumentPickerRepository>(
  (ref) => DocumentPickerRepositoryImpl(ref.watch(attachmentPickerRepositoryProvider)),
);

ServicesRepository _repo(Ref ref) => ref.watch(servicesRepositoryProvider);

final getServiceCategoriesProvider = Provider((ref) => GetServiceCategories(_repo(ref)));
final getServicesInfoProvider = Provider((ref) => GetServicesInfo(_repo(ref)));
final searchProvidersProvider = Provider((ref) => SearchProviders(_repo(ref)));
final getProviderProvider = Provider((ref) => GetProvider(_repo(ref)));
final getProviderReviewsProvider = Provider((ref) => GetProviderReviews(_repo(ref)));
final setProviderFavoriteProvider = Provider((ref) => SetProviderFavorite(_repo(ref)));
final getFavoriteProvidersProvider = Provider((ref) => GetFavoriteProviders(_repo(ref)));
final getMyProviderProvider = Provider((ref) => GetMyProvider(_repo(ref)));
final saveMyProviderProvider = Provider((ref) => SaveMyProvider(_repo(ref)));
final submitMyProviderProvider = Provider((ref) => SubmitMyProvider(_repo(ref)));
final saveOfferingProvider = Provider((ref) => SaveOffering(_repo(ref)));
final deleteOfferingProvider = Provider((ref) => DeleteOffering(_repo(ref)));
final uploadServiceImageProvider = Provider((ref) => UploadServiceImage(_repo(ref)));
final pickAndUploadServicePhotoProvider = Provider(
  (ref) => PickAndUploadServicePhoto(ref.watch(mediaPickerRepositoryProvider), _repo(ref)),
);
final pickProviderDocumentProvider = Provider((ref) => PickProviderDocument(ref.watch(documentPickerRepositoryProvider)));
final uploadProviderDocumentProvider = Provider((ref) => UploadProviderDocument(_repo(ref)));
final deleteProviderDocumentProvider = Provider((ref) => DeleteProviderDocument(_repo(ref)));
final createServiceRequestProvider = Provider((ref) => CreateServiceRequest(_repo(ref)));
final getServiceRequestsProvider = Provider((ref) => GetServiceRequests(_repo(ref)));
final markServiceRequestViewedProvider = Provider((ref) => MarkServiceRequestViewed(_repo(ref)));
final respondServiceRequestProvider = Provider((ref) => RespondServiceRequest(_repo(ref)));
final reviewServiceProvider = Provider((ref) => ReviewService(_repo(ref)));
final replyServiceReviewProvider = Provider((ref) => ReplyServiceReview(_repo(ref)));
final reportServiceProvider = Provider((ref) => ReportService(_repo(ref)));
