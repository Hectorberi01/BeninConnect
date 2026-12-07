import 'package:beninconnect/features/services/data/models/service_json.dart';
import 'package:beninconnect/features/services/domain/entities/contact_preference.dart';
import 'package:beninconnect/features/services/domain/entities/document_kind.dart';
import 'package:beninconnect/features/services/domain/entities/document_status.dart';
import 'package:beninconnect/features/services/domain/entities/legal_status.dart';
import 'package:beninconnect/features/services/domain/entities/my_provider.dart';
import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/provider_card.dart';
import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';
import 'package:beninconnect/features/services/domain/entities/provider_document.dart';
import 'package:beninconnect/features/services/domain/entities/provider_input.dart';
import 'package:beninconnect/features/services/domain/entities/provider_page.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/review_page.dart';
import 'package:beninconnect/features/services/domain/entities/service_hidden_reason.dart';
import 'package:beninconnect/features/services/domain/entities/service_offering.dart';
import 'package:beninconnect/features/services/domain/entities/service_review.dart';
import 'package:beninconnect/features/services/domain/entities/verification_level.dart';

/// Conversion JSON des prestataires, offres et avis.
abstract final class ProviderModel {
  static ProviderCard card(Map<String, Object?> j) => ProviderCard(
        id: j.str('id'),
        displayName: j.str('displayName'),
        photoPath: j.optStr('photoPath'),
        city: j.str('city'),
        categoryName: j.str('categoryName'),
        categoryIcon: j.str('categoryIcon'),
        ratingAverage: j.dbl('ratingAverage'),
        ratingCount: j.integer('ratingCount'),
        priceFrom: j.optDbl('priceFrom'),
        currency: j.str('currency'),
        verificationLevel: VerificationLevel.fromApi(j['verificationLevel']),
        servesAtHome: j.flag('servesAtHome'),
        hasPremises: j.flag('hasPremises'),
        distanceKm: j.optDbl('distanceKm'),
        isFavorite: j.flag('isFavorite'),
      );

  static List<ProviderCard> cards(Object? json) =>
      (json as List<Object?>? ?? const []).cast<Map<String, Object?>>().map(card).toList();

  static ProviderPage page(Map<String, Object?> j) =>
      ProviderPage(items: cards(j['items']), total: j.integer('total'), nextCursor: j.optStr('nextCursor'));

  static ServiceOffering offering(Map<String, Object?> j) => ServiceOffering(
        id: j.str('id'),
        categoryId: j.str('categoryId'),
        categoryName: j.str('categoryName'),
        requiresQualification: j.flag('requiresQualification'),
        title: j.str('title'),
        description: j.str('description'),
        priceType: PriceType.fromApi(j['priceType']),
        priceAmount: j.optDbl('priceAmount'),
        currency: j.str('currency'),
        durationMinutes: j.optInt('durationMinutes'),
        images: j.strings('images'),
        isActive: j['isActive'] as bool? ?? true,
        hiddenReason: ServiceHiddenReason.fromApi(j['hiddenReason']),
      );

  static ServiceReview review(Map<String, Object?> j) => ServiceReview(
        id: j.str('id'),
        authorName: j.str('authorName'),
        rating: j.integer('rating'),
        comment: j.optStr('comment'),
        createdAt: j.date('createdAt'),
        updatedAt: j.optDate('updatedAt'),
        providerReply: j.optStr('providerReply'),
      );

  static ReviewPage reviewPage(Map<String, Object?> j) => ReviewPage(
        items: j.maps('items').map(review).toList(),
        total: j.integer('total'),
        nextCursor: j.optStr('nextCursor'),
      );

  static ProviderDetail detail(Map<String, Object?> j) => ProviderDetail(
        id: j.str('id'),
        displayName: j.str('displayName'),
        bio: j.optStr('bio'),
        photoPath: j.optStr('photoPath'),
        city: j.str('city'),
        serviceRadiusKm: j.integer('serviceRadiusKm'),
        servesAtHome: j.flag('servesAtHome'),
        hasPremises: j.flag('hasPremises'),
        legalStatus: LegalStatus.fromApi(j['legalStatus']),
        verificationLevel: VerificationLevel.fromApi(j['verificationLevel']),
        ratingAverage: j.dbl('ratingAverage'),
        ratingCount: j.integer('ratingCount'),
        medianResponseMinutes: j.optInt('medianResponseMinutes'),
        phone: j.optStr('phone'),
        memberSince: j.optDate('memberSince'),
        isFavorite: j.flag('isFavorite'),
        isMine: j.flag('isMine'),
        hasRegulatedServices: j.flag('hasRegulatedServices'),
        offerings: j.maps('offerings').map(offering).toList(),
        reviews: reviewPage(j['reviews'] as Map<String, Object?>? ?? const {}),
      );

  static ProviderDocument document(Map<String, Object?> j) => ProviderDocument(
        id: j.str('id'),
        kind: DocumentKind.fromApi(j['kind']),
        originalName: j.str('originalName'),
        status: DocumentStatus.fromApi(j['status']),
        reviewNote: j.optStr('reviewNote'),
        uploadedAt: j.date('uploadedAt'),
      );

  static ProviderInput input(Map<String, Object?> j) => ProviderInput(
        displayName: j.str('displayName'),
        bio: j.optStr('bio'),
        photoPath: j.optStr('photoPath'),
        phone: j.optStr('phone'),
        phoneIsPublic: j.flag('phoneIsPublic'),
        contactPreference: ContactPreference.fromApi(j['contactPreference']),
        legalStatus: LegalStatus.fromApi(j['legalStatus']),
        siret: j.optStr('siret'),
        ifu: j.optStr('ifu'),
        country: j.str('country'),
        city: j.str('city'),
        postalCode: j.optStr('postalCode'),
        latitude: j.dbl('latitude'),
        longitude: j.dbl('longitude'),
        serviceRadiusKm: j.integer('serviceRadiusKm'),
        servesAtHome: j.flag('servesAtHome'),
        hasPremises: j.flag('hasPremises'),
      );

  static MyProvider mine(Map<String, Object?> j) => MyProvider(
        id: j.str('id'),
        profile: input(j),
        status: ProviderStatus.fromApi(j['status']),
        reviewNote: j.optStr('reviewNote'),
        qualificationDeclared: j.flag('qualificationDeclared'),
        verificationLevel: VerificationLevel.fromApi(j['verificationLevel']),
        hiddenReason: ServiceHiddenReason.fromApi(j['hiddenReason']),
        ratingAverage: j.dbl('ratingAverage'),
        ratingCount: j.integer('ratingCount'),
        currency: j.str('currency'),
        offerings: j.maps('offerings').map(offering).toList(),
        documents: j.maps('documents').map(document).toList(),
      );

  static Map<String, Object?> inputToJson(ProviderInput p) => {
        'displayName': p.displayName,
        'bio': p.bio,
        'photoPath': p.photoPath,
        'phone': p.phone,
        'phoneIsPublic': p.phoneIsPublic,
        'contactPreference': p.contactPreference.apiValue,
        'legalStatus': p.legalStatus.apiValue,
        'siret': p.siret,
        'ifu': p.ifu,
        'country': p.country,
        'city': p.city,
        'postalCode': p.postalCode,
        'latitude': p.latitude,
        'longitude': p.longitude,
        'serviceRadiusKm': p.serviceRadiusKm,
        'servesAtHome': p.servesAtHome,
        'hasPremises': p.hasPremises,
      };
}
