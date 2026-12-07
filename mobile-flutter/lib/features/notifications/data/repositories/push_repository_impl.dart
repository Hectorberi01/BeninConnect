import 'package:beninconnect/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:beninconnect/features/notifications/domain/entities/push_payload.dart';
import 'package:beninconnect/features/notifications/domain/repositories/push_repository.dart';

class PushRepositoryImpl implements PushRepository {
  PushRepositoryImpl(this._source);

  final PushMessagingDataSource _source;

  @override
  bool get isAvailable => _source.isAvailable;

  @override
  Future<String?> register() => _source.register();

  @override
  Stream<String> get tokenRefreshes => _source.tokenRefreshes;

  @override
  Stream<PushPayload> get received => _source.received;

  @override
  Stream<PushPayload> get opened => _source.opened;

  @override
  Future<PushPayload?> initialPayload() => _source.initialPayload();

  @override
  Future<void> showLocal(PushPayload payload) => _source.showLocal(payload);

  @override
  Future<void> deleteToken() => _source.deleteToken();
}
