import 'package:beninconnect/features/voyages/domain/entities/voyage_stats.dart';
import 'package:beninconnect/features/voyages/domain/repositories/voyages_repository.dart';

class GetVoyageStats {
  const GetVoyageStats(this._r);

  final VoyagesRepository _r;

  Future<VoyageStats> call(String userId) => _r.getStats(userId);
}
