import 'package:beninconnect/features/events/domain/repositories/events_repository.dart';

class GetEventCategories {
  const GetEventCategories(this._r);

  final EventsRepository _r;

  Future<List<String>> call() => _r.getCategories();
}
