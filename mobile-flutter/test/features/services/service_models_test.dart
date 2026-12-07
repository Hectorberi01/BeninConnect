import 'package:beninconnect/features/services/data/models/provider_model.dart';
import 'package:beninconnect/features/services/data/models/service_request_model.dart';
import 'package:beninconnect/features/services/domain/entities/new_service_request.dart';
import 'package:beninconnect/features/services/domain/entities/price_type.dart';
import 'package:beninconnect/features/services/domain/entities/provider_status.dart';
import 'package:beninconnect/features/services/domain/entities/service_request_status.dart';
import 'package:beninconnect/features/services/domain/entities/verification_level.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('page de prestataires', () {
    final page = ProviderModel.page({
      'items': [
        {'id': 'p1', 'displayName': 'Awa', 'verificationLevel': 'Pro', 'priceFrom': 30, 'distanceKm': 4.2},
      ],
      'total': 1,
      'nextCursor': null,
    });
    final card = page.items.single;
    expect(page.total, 1);
    expect(page.nextCursor, isNull);
    expect(card.verificationLevel, VerificationLevel.pro);
    expect(card.priceFrom, 30);
    expect(card.distanceKm, 4.2);
  });

  test('mon profil : champs à plat, offres et justificatifs', () {
    final mine = ProviderModel.mine({
      'id': 'm1',
      'status': 'PendingReview',
      'displayName': 'Awa Coiffure',
      'country': 'BJ',
      'city': 'Cotonou',
      'latitude': 6.37,
      'longitude': 2.39,
      'serviceRadiusKm': 15,
      'servesAtHome': true,
      'currency': 'XOF',
      'offerings': [
        {'id': 'o1', 'title': 'Tresses', 'priceType': 'Fixed', 'priceAmount': 5000, 'currency': 'XOF', 'images': ['a.jpg']},
      ],
      'documents': [
        {'id': 'd1', 'kind': 'Identity', 'status': 'Approved', 'originalName': 'cni.pdf', 'uploadedAt': '2026-12-01T10:00:00Z'},
      ],
    });
    expect(mine.status, ProviderStatus.pendingReview);
    expect(mine.profile.city, 'Cotonou');
    expect(mine.profile.serviceRadiusKm, 15);
    expect(mine.offerings.single.priceType, PriceType.fixed);
    expect(mine.offerings.single.isActive, isTrue);
    expect(mine.documents.single.originalName, 'cni.pdf');
    expect(ProviderModel.inputToJson(mine.profile)['country'], 'BJ');
  });

  test('demande : statut, rôle et date seule envoyée', () {
    final item = ServiceRequestModel.item({
      'id': 'r1',
      'status': 'Viewed',
      'clientName': 'Koffi',
      'providerName': 'Awa',
      'isProvider': true,
      'createdAt': '2026-12-01T10:00:00Z',
    });
    expect(item.status, ServiceRequestStatus.viewed);
    expect(item.isOpen, isTrue);
    expect(item.otherName, 'Koffi');

    final json = ServiceRequestModel.newRequestToJson(
      NewServiceRequest(offeringId: 'o1', message: 'Bonjour', preferredDate: DateTime(2026, 12, 5)),
    );
    expect(json['preferredDate'], '2026-12-05');
    expect(json['city'], isNull);
  });
}
