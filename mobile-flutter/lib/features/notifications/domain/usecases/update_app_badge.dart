import 'package:beninconnect/features/notifications/domain/repositories/app_badge_repository.dart';

class UpdateAppBadge {
  const UpdateAppBadge(this._repository);

  final AppBadgeRepository _repository;

  Future<void> call(int count) => _repository.show(count < 0 ? 0 : count);
}
