import 'package:beninconnect/features/notifications/data/datasources/app_badge_data_source.dart';
import 'package:beninconnect/features/notifications/domain/repositories/app_badge_repository.dart';

class AppBadgeRepositoryImpl implements AppBadgeRepository {
  AppBadgeRepositoryImpl(this._source);

  final AppBadgeDataSource _source;

  @override
  Future<void> show(int count) => _source.show(count);
}
