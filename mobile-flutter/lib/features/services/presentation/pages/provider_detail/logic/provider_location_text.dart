import 'package:beninconnect/features/services/domain/entities/provider_detail.dart';

/// « Cotonou · se déplace jusqu'à 15 km · reçoit sur place ».
abstract final class ProviderLocationText {
  static String of(ProviderDetail p) => [
        p.city,
        if (p.servesAtHome) 'se déplace jusqu’à ${p.serviceRadiusKm} km',
        if (p.hasPremises) 'reçoit sur place',
      ].join(' · ');
}
