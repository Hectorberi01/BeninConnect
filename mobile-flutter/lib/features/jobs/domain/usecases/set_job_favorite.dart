import 'package:beninconnect/features/jobs/domain/repositories/jobs_repository.dart';

class SetJobFavorite {
  const SetJobFavorite(this._r);

  final JobsRepository _r;

  Future<void> call(String id, {required bool favorite}) => _r.setFavorite(id, favorite: favorite);
}
