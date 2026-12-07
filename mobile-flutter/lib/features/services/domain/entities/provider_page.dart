import 'package:beninconnect/features/services/domain/entities/provider_card.dart';

/// Page de résultats ; nextCursor null : dernière page.
class ProviderPage {
  const ProviderPage({required this.items, required this.total, this.nextCursor});

  final List<ProviderCard> items;
  final int total;
  final String? nextCursor;
}
