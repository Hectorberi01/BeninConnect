import 'package:beninconnect/features/services/domain/entities/provider_card.dart';

/// Ajoute une page sans doublon.
abstract final class ProviderListMerger {
  static List<ProviderCard> append(List<ProviderCard> current, List<ProviderCard> page) {
    final seen = {for (final p in current) p.id};
    return [...current, for (final p in page) if (seen.add(p.id)) p];
  }
}
